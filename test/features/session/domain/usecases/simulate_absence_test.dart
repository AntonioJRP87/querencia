import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/time_rules.dart';
import 'package:querencia/features/session/domain/entities/invalid_absence_failure.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';
import 'package:querencia/features/session/domain/usecases/open_session.dart';
import 'package:querencia/features/session/domain/usecases/simulate_absence.dart';

import '../../../../support/fake_game_clock.dart';
import '../../../../support/mock_session_repository.dart';

void main() {
  const rules = TimeRules(
    stepMinutes: 15,
    maxCatchUpDays: 60,
    autosaveSeconds: 30,
  );
  final now = DateTime(2026, 3, 10, 12);

  late MockSessionRepository repository;
  late FakeGameClock clock;
  late SimulateAbsence simulate;

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  setUp(() {
    repository = MockSessionRepository();
    clock = FakeGameClock(now);
    simulate = SimulateAbsence(repository: repository, clock: clock);

    when(
      () => repository.saveLastPlayedAt(any()),
    ).thenAnswer((_) async => right(unit));
  });

  test('saves the last played time N days before now', () async {
    final result = await simulate(3);

    expect(result, right<Failure, Unit>(unit));
    verify(
      () => repository.saveLastPlayedAt(now.subtract(const Duration(days: 3))),
    ).called(1);
  });

  test('does not read anything: it forces the saved time', () async {
    await simulate(1);

    verifyNever(() => repository.getSnapshot());
  });

  test('uses the game clock, accelerated or not', () async {
    clock.set(DateTime(2027, 1, 5, 8));

    await simulate(2);

    verify(
      () => repository.saveLastPlayedAt(DateTime(2027, 1, 3, 8)),
    ).called(1);
  });

  test('one day is enough', () async {
    expect((await simulate(1)).isRight(), isTrue);
  });

  for (final days in [0, -1, -30]) {
    test('$days days is rejected and nothing is saved', () async {
      final result = await simulate(days);

      expect(result.getLeft().toNullable(), isA<InvalidAbsenceFailure>());
      verifyNever(() => repository.saveLastPlayedAt(any()));
    });
  }

  test('a failure of the repository is returned', () async {
    when(() => repository.saveLastPlayedAt(any())).thenAnswer(
      (_) async => left(const StorageFailure('cannot save')),
    );

    expect(
      await simulate(3),
      left<Failure, Unit>(const StorageFailure('cannot save')),
    );
  });

  group('and then opening the game', () {
    /// A repository that remembers the last played time, as the real one.
    late DateTime? stored;

    setUp(() {
      stored = now;
      when(() => repository.saveLastPlayedAt(any())).thenAnswer((call) async {
        stored = call.positionalArguments.first as DateTime;
        return right(unit);
      });
      when(() => repository.getSnapshot()).thenAnswer(
        (_) async => right(
          SessionSnapshot(lastPlayedAt: stored, hasSavedGame: true),
        ),
      );
    });

    OpenSession open() =>
        OpenSession(repository: repository, clock: clock, rules: rules);

    test('three days away recovers 288 steps', () async {
      await simulate(3);

      final catchUp = (await open()(const NoParams())).getRight().toNullable()!;

      expect(catchUp.steps, 288);
      expect(catchUp.wasCapped, isFalse);
    });

    test('a very long absence is cut to the limit', () async {
      await simulate(100);

      final catchUp = (await open()(const NoParams())).getRight().toNullable()!;

      expect(catchUp.wasCapped, isTrue);
      expect(catchUp.steps, 60 * 96);
    });
  });
}
