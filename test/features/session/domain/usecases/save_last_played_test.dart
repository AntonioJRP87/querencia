import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';
import 'package:querencia/features/session/domain/usecases/save_last_played.dart';

import '../../../../support/fake_game_clock.dart';
import '../../../../support/mock_session_repository.dart';

void main() {
  final now = DateTime(2026, 3, 10, 12);

  late MockSessionRepository repository;
  late FakeGameClock clock;
  late SaveLastPlayed saveLastPlayed;

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  setUp(() {
    repository = MockSessionRepository();
    clock = FakeGameClock(now);
    saveLastPlayed = SaveLastPlayed(repository: repository, clock: clock);

    when(() => repository.saveLastPlayedAt(any())).thenAnswer(
      (_) async => right(unit),
    );
  });

  void givenLastPlayed(DateTime? time) =>
      when(() => repository.getSnapshot()).thenAnswer(
        (_) async => right(
          SessionSnapshot(lastPlayedAt: time, hasSavedGame: time != null),
        ),
      );

  Future<Either<Failure, Unit>> run() => saveLastPlayed(const NoParams());

  test('saves the current time when the game was never played', () async {
    givenLastPlayed(null);

    expect(await run(), right<Failure, Unit>(unit));
    verify(() => repository.saveLastPlayedAt(now)).called(1);
  });

  test('saves the current time when it is later than the saved one', () async {
    givenLastPlayed(now.subtract(const Duration(minutes: 30)));

    await run();

    verify(() => repository.saveLastPlayedAt(now)).called(1);
  });

  test('saves again as time goes by', () async {
    givenLastPlayed(null);
    await run();
    clock.advance(const Duration(seconds: 30));
    await run();

    verify(() => repository.saveLastPlayedAt(now)).called(1);
    verify(
      () => repository.saveLastPlayedAt(now.add(const Duration(seconds: 30))),
    ).called(1);
  });

  group('the last played time never goes back', () {
    test('a clock behind the saved time changes nothing', () async {
      givenLastPlayed(now.add(const Duration(days: 2)));

      expect(await run(), right<Failure, Unit>(unit));
      verifyNever(() => repository.saveLastPlayedAt(any()));
    });

    test('the same instant changes nothing', () async {
      givenLastPlayed(now);

      expect(await run(), right<Failure, Unit>(unit));
      verifyNever(() => repository.saveLastPlayedAt(any()));
    });
  });

  group('errors', () {
    test('a snapshot that cannot be read is returned', () async {
      const failure = StorageFailure('cannot read');
      when(() => repository.getSnapshot()).thenAnswer(
        (_) async => left(failure),
      );

      expect(await run(), left<Failure, Unit>(failure));
      verifyNever(() => repository.saveLastPlayedAt(any()));
    });

    test('a time that cannot be saved is returned', () async {
      const failure = StorageFailure('cannot save');
      givenLastPlayed(null);
      when(() => repository.saveLastPlayedAt(any())).thenAnswer(
        (_) async => left(failure),
      );

      expect(await run(), left<Failure, Unit>(failure));
    });
  });
}
