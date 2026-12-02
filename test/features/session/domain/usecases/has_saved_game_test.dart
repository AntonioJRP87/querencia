import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';
import 'package:querencia/features/session/domain/usecases/has_saved_game.dart';

import '../../../../support/mock_session_repository.dart';

void main() {
  late MockSessionRepository repository;
  late HasSavedGame hasSavedGame;

  setUp(() {
    repository = MockSessionRepository();
    hasSavedGame = HasSavedGame(repository);
  });

  void givenSnapshot(SessionSnapshot snapshot) =>
      when(() => repository.getSnapshot()).thenAnswer(
        (_) async => right(snapshot),
      );

  test('is true when a game was saved', () async {
    givenSnapshot(
      SessionSnapshot(lastPlayedAt: DateTime(2026), hasSavedGame: true),
    );

    expect(await hasSavedGame(const NoParams()), right<Failure, bool>(true));
  });

  test('is false when there is no saved game', () async {
    givenSnapshot(const SessionSnapshot.empty());

    expect(await hasSavedGame(const NoParams()), right<Failure, bool>(false));
  });

  test('a game can be saved without ever having been played', () async {
    givenSnapshot(
      const SessionSnapshot(lastPlayedAt: null, hasSavedGame: true),
    );

    expect(await hasSavedGame(const NoParams()), right<Failure, bool>(true));
  });

  test('returns the failure when the answer cannot be read', () async {
    const failure = StorageFailure('cannot read');
    when(() => repository.getSnapshot()).thenAnswer((_) async => left(failure));

    expect(await hasSavedGame(const NoParams()), left<Failure, bool>(failure));
  });
}
