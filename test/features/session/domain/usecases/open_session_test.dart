import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/catch_up.dart';
import 'package:querencia/core/time/time_rules.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';
import 'package:querencia/features/session/domain/usecases/open_session.dart';

import '../../../../support/fake_app_logger.dart';
import '../../../../support/fake_game_clock.dart';
import '../../../../support/mock_session_repository.dart';

class _MockEnsureGameSave extends Mock implements UseCase<Object?, NoParams> {}

void main() {
  const rules = TimeRules(
    stepMinutes: 15,
    maxCatchUpDays: 60,
    autosaveSeconds: 30,
  );
  final now = DateTime(2026, 3, 10, 12);

  late MockSessionRepository repository;
  late FakeGameClock clock;
  late OpenSession openSession;

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  setUp(() {
    repository = MockSessionRepository();
    clock = FakeGameClock(now);
    openSession = OpenSession(
      repository: repository,
      clock: clock,
      rules: rules,
    );

    when(() => repository.saveLastPlayedAt(any())).thenAnswer(
      (_) async => right(unit),
    );
  });

  void givenSnapshot(SessionSnapshot snapshot) =>
      when(() => repository.getSnapshot()).thenAnswer(
        (_) async => right(snapshot),
      );

  Future<Either<Failure, CatchUp>> run() => openSession(const NoParams());

  group('first opening (empty)', () {
    setUp(() => givenSnapshot(SessionSnapshot.empty));

    test('there is nothing to catch up with', () async {
      expect(await run(), right<Failure, CatchUp>(CatchUp.none));
    });

    test('saves the current time as the last played time', () async {
      await run();

      verify(() => repository.saveLastPlayedAt(now)).called(1);
    });
  });

  group('after an absence', () {
    test('calculates the steps and saves the new time', () async {
      final last = now.subtract(const Duration(hours: 1));
      givenSnapshot(SessionSnapshot(lastPlayedAt: last, hasSavedGame: true));

      final result = await run();

      expect(
        result,
        right<Failure, CatchUp>(
          CatchUp(
            previousLastPlayedAt: last,
            elapsed: const Duration(hours: 1),
            steps: 4,
            wasCapped: false,
            clockWentBack: false,
          ),
        ),
      );
      verify(() => repository.saveLastPlayedAt(now)).called(1);
    });

    test('an absence longer than the limit is capped', () async {
      final last = now.subtract(const Duration(days: 90));
      givenSnapshot(SessionSnapshot(lastPlayedAt: last, hasSavedGame: true));

      final catchUp = (await run()).getRight().toNullable()!;

      expect(catchUp.wasCapped, isTrue);
      expect(catchUp.steps, 60 * 24 * 4);
      verify(() => repository.saveLastPlayedAt(now)).called(1);
    });

    test('opening at the same instant saves nothing new', () async {
      givenSnapshot(SessionSnapshot(lastPlayedAt: now, hasSavedGame: true));

      final catchUp = (await run()).getRight().toNullable()!;

      expect(catchUp.steps, 0);
      verifyNever(() => repository.saveLastPlayedAt(any()));
    });
  });

  group('the device clock went back', () {
    final last = DateTime(2026, 3, 12, 9);

    setUp(
      () => givenSnapshot(
        SessionSnapshot(lastPlayedAt: last, hasSavedGame: true),
      ),
    );

    test('no time passed and the clock is flagged', () async {
      final catchUp = (await run()).getRight().toNullable()!;

      expect(catchUp.clockWentBack, isTrue);
      expect(catchUp.elapsed, Duration.zero);
      expect(catchUp.steps, 0);
      expect(catchUp.previousLastPlayedAt, last);
    });

    test('the last played time never goes back', () async {
      await run();

      verifyNever(() => repository.saveLastPlayedAt(any()));
    });
  });

  group('errors', () {
    test(
      'a snapshot that cannot be read is returned and nothing is saved',
      () async {
        const failure = StorageFailure('cannot read');
        when(() => repository.getSnapshot()).thenAnswer(
          (_) async => left(failure),
        );

        expect(await run(), left<Failure, CatchUp>(failure));
        verifyNever(() => repository.saveLastPlayedAt(any()));
      },
    );

    test('a time that cannot be saved is returned as a failure', () async {
      const failure = StorageFailure('cannot save');
      givenSnapshot(SessionSnapshot.empty);
      when(() => repository.saveLastPlayedAt(any())).thenAnswer(
        (_) async => left(failure),
      );

      expect(await run(), left<Failure, CatchUp>(failure));
    });
  });

  test('reads the time only from the injected clock', () async {
    givenSnapshot(SessionSnapshot.empty);
    clock.set(DateTime(2031, 7, 4, 18, 30));

    await run();

    verify(
      () => repository.saveLastPlayedAt(DateTime(2031, 7, 4, 18, 30)),
    ).called(1);
  });

  group('the game save of the world (spec 009, RF-19)', () {
    late _MockEnsureGameSave ensureGameSave;
    late FakeAppLogger logger;

    setUpAll(() => registerFallbackValue(const NoParams()));

    setUp(() {
      ensureGameSave = _MockEnsureGameSave();
      logger = FakeAppLogger();
      openSession = OpenSession(
        repository: repository,
        clock: clock,
        rules: rules,
        ensureGameSave: ensureGameSave,
        logger: logger,
      );
      givenSnapshot(SessionSnapshot.empty);
    });

    test('is ensured at every opening', () async {
      when(
        () => ensureGameSave(any()),
      ).thenAnswer((_) async => right<Failure, Object?>(Object()));

      await run();
      await run();

      verify(() => ensureGameSave(const NoParams())).called(2);
      expect(logger.calls, isEmpty);
    });

    test('a failure is logged and the opening goes on', () async {
      when(() => ensureGameSave(any())).thenAnswer(
        (_) async => left<Failure, Object?>(const StorageFailure('broken')),
      );

      expect(await run(), right<Failure, CatchUp>(CatchUp.none));
      verify(() => repository.saveLastPlayedAt(now)).called(1);
      expect(logger.errors, hasLength(1));
      expect(logger.errors.single.message, contains('broken'));
    });

    test('goes on even if the session cannot be read', () async {
      when(
        () => ensureGameSave(any()),
      ).thenAnswer((_) async => right<Failure, Object?>(Object()));
      when(() => repository.getSnapshot()).thenAnswer(
        (_) async => left(const StorageFailure('no session')),
      );

      await run();

      verify(() => ensureGameSave(const NoParams())).called(1);
    });
  });
}
