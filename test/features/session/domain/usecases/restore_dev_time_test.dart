import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/adjustable_game_clock.dart';
import 'package:querencia/features/session/domain/entities/dev_time_state.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';
import 'package:querencia/features/session/domain/usecases/restore_dev_time.dart';

import '../../../../support/fake_game_clock.dart';
import '../../../../support/mock_session_repository.dart';

void main() {
  final start = DateTime(2026, 3, 10, 12);

  late MockSessionRepository repository;
  late FakeGameClock base;
  late List<(int, Duration)> changes;
  late AdjustableGameClock clock;
  late RestoreDevTime restore;

  setUpAll(() => registerFallbackValue(DevTimeState.normal));

  setUp(() {
    repository = MockSessionRepository();
    base = FakeGameClock(start);
    changes = [];
    clock = AdjustableGameClock(
      base: base,
      onChanged: (s, o) => changes.add((s, o)),
    );
    restore = RestoreDevTime(repository: repository, clock: clock, base: base);
  });

  void given({
    DevTimeState state = DevTimeState.normal,
    DateTime? lastPlayed,
  }) {
    when(() => repository.getDevTimeState()).thenAnswer(
      (_) async => right(state),
    );
    when(() => repository.getSnapshot()).thenAnswer(
      (_) async => right(
        SessionSnapshot(
          lastPlayedAt: lastPlayed,
          hasSavedGame: lastPlayed != null,
        ),
      ),
    );
  }

  test('puts back the speed and the offset that were saved', () async {
    given(state: const DevTimeState(speed: 60, offset: Duration(days: 2)));

    final result = await restore(const NoParams());

    expect(result, right<Failure, Unit>(unit));
    expect(clock.speed, 60);
    expect(clock.now(), start.add(const Duration(days: 2)));
  });

  test('normal time stays normal when nothing was saved', () async {
    given(lastPlayed: start);

    await restore(const NoParams());

    expect(clock.speed, 1);
    expect(clock.now(), start);
  });

  test('never leaves the game time behind the last played time, so the next '
      'opening does not see a clock that went back', () async {
    given(
      state: const DevTimeState(speed: 60, offset: Duration(hours: 1)),
      lastPlayed: start.add(const Duration(days: 1)),
    );

    await restore(const NoParams());

    expect(clock.speed, 60);
    expect(clock.now(), start.add(const Duration(days: 1)));
  });

  test('a last played time that is behind (a simulated absence) changes '
      'nothing', () async {
    given(
      state: const DevTimeState(speed: 1, offset: Duration(hours: 1)),
      lastPlayed: start.subtract(const Duration(days: 3)),
    );

    await restore(const NoParams());

    expect(clock.now(), start.add(const Duration(hours: 1)));
  });

  test('the game was never played: only the saved state counts', () async {
    given(
      state: const DevTimeState(speed: 1440, offset: Duration(minutes: 5)),
    );

    await restore(const NoParams());

    expect(clock.speed, 1440);
    expect(clock.now(), start.add(const Duration(minutes: 5)));
  });

  test('does not save anything: restoring is not a change', () async {
    given(state: const DevTimeState(speed: 60, offset: Duration(days: 1)));

    await restore(const NoParams());

    expect(changes, isEmpty);
    verifyNever(() => repository.saveDevTimeState(any()));
  });

  test(
    'a state that cannot be read is returned and the clock stays normal',
    () async {
      when(() => repository.getDevTimeState()).thenAnswer(
        (_) async => left(const StorageFailure('cannot read')),
      );
      when(() => repository.getSnapshot()).thenAnswer(
        (_) async => right(SessionSnapshot.empty),
      );

      expect(
        await restore(const NoParams()),
        left<Failure, Unit>(const StorageFailure('cannot read')),
      );
      expect(clock.speed, 1);
      expect(clock.now(), start);
    },
  );

  test('a snapshot that cannot be read is returned and the clock stays '
      'normal', () async {
    when(() => repository.getDevTimeState()).thenAnswer(
      (_) async => right(const DevTimeState(speed: 60, offset: Duration.zero)),
    );
    when(() => repository.getSnapshot()).thenAnswer(
      (_) async => left(const StorageFailure('cannot read session')),
    );

    expect(
      await restore(const NoParams()),
      left<Failure, Unit>(const StorageFailure('cannot read session')),
    );
    expect(clock.speed, 1);
  });
}
