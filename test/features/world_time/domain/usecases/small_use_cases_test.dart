import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules_read.dart';
import 'package:querencia/features/world_time/domain/usecases/ensure_game_save.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_rules.dart';
import 'package:querencia/features/world_time/domain/usecases/save_hemisphere_preference.dart';

import '../../../../support/fake_app_logger.dart';
import '../../../../support/fake_game_clock.dart';
import '../../../../support/mock_world_time_repository.dart';
import 'world_time_test_rules.dart';

void main() {
  late MockWorldTimeRepository repository;
  late FakeAppLogger logger;

  setUpAll(() {
    registerFallbackValue(GameSave(seed: 0, createdAt: DateTime(2000)));
    registerFallbackValue(HemispherePreference.automatic);
  });

  setUp(() {
    repository = MockWorldTimeRepository();
    logger = FakeAppLogger();
  });

  const storage = StorageFailure('broken');

  group('LoadWorldTimeRules (RF-43)', () {
    test('logs each problem with its file and field and gives the rules '
        'with their defaults', () async {
      when(() => repository.loadRules()).thenAnswer(
        (_) async => const WorldTimeRulesRead(
          rules: WorldTimeDefaults.rules,
          issues: [
            DesignDataIssue(
              file: 'world_time.json',
              path: 'light.spring.sunrise',
              reason: 'must be an hour HH:MM',
            ),
            DesignDataIssue(
              file: 'world_time.json',
              path: 'effects',
              reason: 'is required',
            ),
          ],
        ),
      );

      final result = await LoadWorldTimeRules(
        repository: repository,
        logger: logger,
      )(const NoParams());

      expect(result, right<Failure, Object>(WorldTimeDefaults.rules));
      expect(logger.errors, hasLength(2));
      expect(logger.errors.first.message, contains('world_time.json'));
      expect(logger.errors.first.message, contains('light.spring.sunrise'));
      expect(logger.errors.last.message, contains('effects'));
    });

    test('logs nothing when the file is right', () async {
      when(() => repository.loadRules()).thenAnswer(
        (_) async =>
            WorldTimeRulesRead(rules: testWorldTimeRules, issues: const []),
      );

      final result = await LoadWorldTimeRules(
        repository: repository,
        logger: logger,
      )(const NoParams());

      expect(result, right<Failure, Object>(testWorldTimeRules));
      expect(logger.calls, isEmpty);
    });
  });

  group('EnsureGameSave (RF-19)', () {
    late MockSeedSource seeds;
    late FakeGameClock clock;
    late EnsureGameSave ensure;
    final existing = GameSave(seed: 7, createdAt: DateTime(2027, 1, 2, 10));

    setUp(() {
      seeds = MockSeedSource();
      clock = FakeGameClock(DateTime(2027, 5, 10, 12));
      ensure = EnsureGameSave(
        repository: repository,
        clock: clock,
        seeds: seeds,
      );
    });

    test('an existing game is read, not changed', () async {
      when(
        () => repository.getGameSave(),
      ).thenAnswer((_) async => right(existing));

      expect(
        await ensure(const NoParams()),
        right<Failure, GameSave>(existing),
      );
      verifyNever(() => repository.createGameSave(any()));
      verifyNever(() => seeds.nextSeed());
    });

    test('without a game, one is created with a new seed and the time of '
        'the clock', () async {
      when(() => repository.getGameSave()).thenAnswer((_) async => right(null));
      when(() => seeds.nextSeed()).thenReturn(0xDEADBEEF);
      when(
        () => repository.createGameSave(any()),
      ).thenAnswer(
        (call) async => right(call.positionalArguments.single as GameSave),
      );

      final created = GameSave(
        seed: 0xDEADBEEF,
        createdAt: DateTime(2027, 5, 10, 12),
      );
      expect(await ensure(const NoParams()), right<Failure, GameSave>(created));
      verify(() => repository.createGameSave(created)).called(1);
    });

    test('a failure to read does not create a game', () async {
      when(
        () => repository.getGameSave(),
      ).thenAnswer((_) async => left(storage));

      expect(await ensure(const NoParams()), left<Failure, GameSave>(storage));
      verifyNever(() => repository.createGameSave(any()));
    });

    test('a failure to save is given back', () async {
      when(() => repository.getGameSave()).thenAnswer((_) async => right(null));
      when(() => seeds.nextSeed()).thenReturn(1);
      when(
        () => repository.createGameSave(any()),
      ).thenAnswer((_) async => left(storage));

      expect(await ensure(const NoParams()), left<Failure, GameSave>(storage));
    });
  });

  group('GetHemisphere (RF-4 to RF-7, RF-9)', () {
    late MockRegionSource region;
    late GetHemisphere getHemisphere;

    setUp(() {
      region = MockRegionSource();
      getHemisphere = GetHemisphere(
        repository: repository,
        regionSource: region,
        rules: testWorldTimeRules.seasons,
        logger: logger,
      );
    });

    void preference(HemispherePreference value) => when(
      () => repository.getHemispherePreference(),
    ).thenAnswer((_) async => right(value));

    Future<HemisphereInfo> info() async =>
        (await getHemisphere(const NoParams())).getOrElse(
          (failure) => fail('$failure'),
        );

    test('automatic: south if the region is in the list, north if not or '
        'if there is none', () async {
      preference(HemispherePreference.automatic);
      for (final (code, expected) in [
        ('AR', Hemisphere.south),
        ('ES', Hemisphere.north),
        (null, Hemisphere.north),
      ]) {
        when(() => region.regionCode()).thenReturn(code);
        expect(
          await info(),
          HemisphereInfo(
            preference: HemispherePreference.automatic,
            effective: expected,
            regionCode: code,
          ),
        );
      }
    });

    test('automatic reads the region again every time (RF-7)', () async {
      preference(HemispherePreference.automatic);
      when(() => region.regionCode()).thenReturn('ES');
      expect((await info()).effective, Hemisphere.north);
      when(() => region.regionCode()).thenReturn('AR');
      expect((await info()).effective, Hemisphere.south);
    });

    test('a chosen hemisphere wins over the region', () async {
      when(() => region.regionCode()).thenReturn('AR');
      preference(HemispherePreference.north);
      expect((await info()).effective, Hemisphere.north);
      preference(HemispherePreference.south);
      when(() => region.regionCode()).thenReturn('ES');
      expect((await info()).effective, Hemisphere.south);
    });

    test('a preference that cannot be read (or is corrupt) gives the north '
        'and is logged (RF-9)', () async {
      when(
        () => repository.getHemispherePreference(),
      ).thenAnswer((_) async => left(storage));
      when(() => region.regionCode()).thenReturn('AR');

      expect(
        await info(),
        const HemisphereInfo(
          preference: null,
          effective: Hemisphere.north,
          regionCode: 'AR',
        ),
      );
      expect(logger.calls, hasLength(1));
      expect(logger.calls.single.message, contains('north'));
    });
  });

  group('SaveHemispherePreference (RF-4)', () {
    test('stores the choice', () async {
      when(
        () => repository.saveHemispherePreference(any()),
      ).thenAnswer((_) async => right(unit));

      final result = await SaveHemispherePreference(
        repository: repository,
      )(HemispherePreference.south);

      expect(result, right<Failure, Unit>(unit));
      verify(
        () => repository.saveHemispherePreference(HemispherePreference.south),
      ).called(1);
    });

    test('gives back a failure to save', () async {
      when(
        () => repository.saveHemispherePreference(any()),
      ).thenAnswer((_) async => left(storage));

      expect(
        await SaveHemispherePreference(
          repository: repository,
        )(HemispherePreference.north),
        left<Failure, Unit>(storage),
      );
    });
  });
}
