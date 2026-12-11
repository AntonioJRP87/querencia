import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_failures.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/get_weather_day.dart';

import '../../../../support/fake_game_clock.dart';
import '../../../../support/mock_world_time_repository.dart';
import 'world_time_test_rules.dart';

class _MockGetHemisphere extends Mock implements GetHemisphere {}

void main() {
  late MockWorldTimeRepository repository;
  late _MockGetHemisphere getHemisphere;
  late FakeGameClock clock;
  late GetWeatherDay getWeatherDay;

  // Created on 1 April 2027 at 09:00; seen on 10 May 2027 at 12:00.
  final save = GameSave(seed: 12345, createdAt: DateTime(2027, 4, 1, 9));
  const may10 = LocalDate(2027, 5, 10);

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const LocalDate(2000, 1, 1));
    registerFallbackValue(
      WeatherDay(
        date: const LocalDate(2000, 1, 1),
        season: Season.spring,
        morning: Weather.sunny,
      ),
    );
  });

  void hemisphere(Hemisphere effective) =>
      when(
        () => getHemisphere(any()),
      ).thenAnswer(
        (_) async => right(
          HemisphereInfo(
            preference: HemispherePreference.automatic,
            effective: effective,
            regionCode: null,
          ),
        ),
      );

  setUp(() {
    repository = MockWorldTimeRepository();
    getHemisphere = _MockGetHemisphere();
    clock = FakeGameClock(DateTime(2027, 5, 10, 12));
    getWeatherDay = GetWeatherDay(
      repository: repository,
      clock: clock,
      rules: testWorldTimeRules,
      timeRules: testTimeRules,
      getHemisphere: getHemisphere,
    );
    when(() => repository.getGameSave()).thenAnswer((_) async => right(save));
    when(
      () => repository.getWeatherDay(any()),
    ).thenAnswer((_) async => right(null));
    when(() => repository.saveWeatherDay(any())).thenAnswer(
      (call) async => right(call.positionalArguments.single as WeatherDay),
    );
    when(
      () => repository.pruneWeatherDaysBefore(any()),
    ).thenAnswer((_) async => right(0));
    hemisphere(Hemisphere.north);
  });

  Future<OutOfRangeReason?> reasonOf(LocalDate date) async =>
      (await getWeatherDay(date)).match(
        (failure) => (failure as OutOfRangeFailure).reason,
        (_) => null,
      );

  group('a day already resolved (RF-24)', () {
    test('is given as it was, without working it out', () async {
      final stored = WeatherDay(
        date: may10,
        season: Season.winter,
        morning: Weather.snow,
      );
      when(
        () => repository.getWeatherDay(may10),
      ).thenAnswer((_) async => right(stored));

      expect(
        await getWeatherDay(may10),
        right<Failure, ResolvedWeatherDay>(
          ResolvedWeatherDay(day: stored, wasStored: true),
        ),
      );
      verifyNever(() => repository.saveWeatherDay(any()));
      verifyNever(() => getHemisphere(any()));
    });

    test('does not change if the hemisphere changed after it was '
        'resolved', () async {
      final stored = WeatherDay(
        date: may10,
        season: Season.spring,
        morning: Weather.rain,
      );
      when(
        () => repository.getWeatherDay(may10),
      ).thenAnswer((_) async => right(stored));
      hemisphere(Hemisphere.south);

      final result = await getWeatherDay(may10);
      expect(result.getRight().toNullable()!.day, stored);
    });
  });

  group('a day not resolved yet (RF-23, RF-24, RF-25)', () {
    test('is worked out with the seed, the date and the season of the '
        'hemisphere, stored and the old days pruned', () async {
      final result = await getWeatherDay(may10);

      final expected = WeatherDay(
        date: may10,
        season: Season.spring,
        morning: Weather.rain,
      );
      expect(
        result,
        right<Failure, ResolvedWeatherDay>(
          ResolvedWeatherDay(day: expected, wasStored: false),
        ),
      );
      verify(() => repository.saveWeatherDay(expected)).called(1);
      verify(
        () => repository.pruneWeatherDaysBefore(
          LocalDate.fromDayNumber(may10.dayNumber - 60),
        ),
      ).called(1);
    });

    test('if the hemisphere cannot be had, the north', () async {
      when(
        () => getHemisphere(any()),
      ).thenAnswer((_) async => left(const StorageFailure('broken')));
      final day = (await getWeatherDay(may10)).getRight().toNullable()!.day;
      expect(day.season, Season.spring);
    });

    test('in the south uses the season of the south', () async {
      hemisphere(Hemisphere.south);
      final day = (await getWeatherDay(may10)).getRight().toNullable()!.day;
      expect(day.season, Season.autumn);
      expect(day.morning, Weather.fog);
    });

    test('gives back what the repository stored', () async {
      final first = WeatherDay(
        date: may10,
        season: Season.summer,
        morning: Weather.sunny,
      );
      when(
        () => repository.saveWeatherDay(any()),
      ).thenAnswer((_) async => right(first));
      expect(
        (await getWeatherDay(may10)).getRight().toNullable()!.day,
        first,
      );
    });

    test('a failure to store it is given back', () async {
      when(
        () => repository.saveWeatherDay(any()),
      ).thenAnswer((_) async => left(const StorageFailure('broken')));
      expect((await getWeatherDay(may10)).isLeft(), isTrue);
    });

    test('with the clock moved on to 2100, only the day asked is worked '
        'out (RF-42)', () async {
      clock.set(DateTime(2100, 1, 1, 12));
      final result = await getWeatherDay(const LocalDate(2100, 1, 1));
      expect(result.isRight(), isTrue);
      verify(() => repository.saveWeatherDay(any())).called(1);
    });
  });

  group('out of range (RF-27): nothing is worked out or stored', () {
    tearDown(() {
      verifyNever(() => repository.saveWeatherDay(any()));
      verifyNever(() => repository.pruneWeatherDaysBefore(any()));
    });

    test('a day in the future', () async {
      expect(await reasonOf(may10.next), OutOfRangeReason.future);
    });

    test('before 06:00 the weather day of the date has not started', () async {
      clock.set(DateTime(2027, 5, 10, 5, 59));
      expect(await reasonOf(may10), OutOfRangeReason.future);
      verifyNever(() => repository.getWeatherDay(any()));
    });

    test('a day before the creation of the game', () async {
      expect(
        await reasonOf(const LocalDate(2027, 3, 31)),
        OutOfRangeReason.beforeCreation,
      );
    });

    test('a day of more than 60 days ago', () async {
      when(() => repository.getGameSave()).thenAnswer(
        (_) async => right(GameSave(seed: 1, createdAt: DateTime(2026))),
      );
      final sixtyAgo = LocalDate.fromDayNumber(may10.dayNumber - 60);
      expect(await reasonOf(sixtyAgo.previous), OutOfRangeReason.tooOld);
    });
  });

  test(
    'a game created before 06:00 starts on the weather day before',
    () async {
      when(() => repository.getGameSave()).thenAnswer(
        (_) async =>
            right(GameSave(seed: 1, createdAt: DateTime(2027, 4, 1, 3))),
      );
      expect(await reasonOf(const LocalDate(2027, 3, 31)), isNull);
      expect(
        await reasonOf(const LocalDate(2027, 3, 30)),
        OutOfRangeReason.beforeCreation,
      );
    },
  );

  test('60 days ago is still in range', () async {
    when(() => repository.getGameSave()).thenAnswer(
      (_) async => right(GameSave(seed: 1, createdAt: DateTime(2026))),
    );
    final sixtyAgo = LocalDate.fromDayNumber(may10.dayNumber - 60);
    expect(await reasonOf(sixtyAgo), isNull);
  });

  test('with the clock back before the creation, the day of the creation '
      'can still be asked (RF-41)', () async {
    clock.set(DateTime(2027, 3, 1, 12));
    expect(await reasonOf(const LocalDate(2027, 4, 1)), isNull);
    expect(
      await reasonOf(const LocalDate(2027, 4, 2)),
      OutOfRangeReason.future,
    );
  });

  test('without a game save there is no weather', () async {
    when(() => repository.getGameSave()).thenAnswer((_) async => right(null));
    expect(
      (await getWeatherDay(may10)).getLeft().toNullable(),
      isA<MissingGameSaveFailure>(),
    );
  });

  test('a failure to read the game save is given back', () async {
    when(
      () => repository.getGameSave(),
    ).thenAnswer((_) async => left(const StorageFailure('broken')));
    expect(
      (await getWeatherDay(may10)).getLeft().toNullable(),
      isA<StorageFailure>(),
    );
  });
}
