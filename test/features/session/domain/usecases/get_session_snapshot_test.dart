import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';
import 'package:querencia/features/session/domain/usecases/get_session_snapshot.dart';

import '../../../../support/mock_session_repository.dart';

void main() {
  late MockSessionRepository repository;
  late GetSessionSnapshot getSessionSnapshot;

  setUp(() {
    repository = MockSessionRepository();
    getSessionSnapshot = GetSessionSnapshot(repository);
  });

  test('returns what the repository has', () async {
    final snapshot = SessionSnapshot(
      lastPlayedAt: DateTime(2026, 3, 10, 12),
      hasSavedGame: true,
    );
    when(() => repository.getSnapshot()).thenAnswer(
      (_) async => right(snapshot),
    );

    expect(
      await getSessionSnapshot(const NoParams()),
      right<Failure, SessionSnapshot>(snapshot),
    );
  });

  test('returns an empty snapshot for a game never played', () async {
    when(() => repository.getSnapshot()).thenAnswer(
      (_) async => right(const SessionSnapshot.empty()),
    );

    final snapshot = (await getSessionSnapshot(
      const NoParams(),
    )).getRight().toNullable()!;

    expect(snapshot.lastPlayedAt, isNull);
    expect(snapshot.hasSavedGame, isFalse);
  });

  test('returns the failure when the snapshot cannot be read', () async {
    const failure = StorageFailure('cannot read');
    when(() => repository.getSnapshot()).thenAnswer((_) async => left(failure));

    expect(
      await getSessionSnapshot(const NoParams()),
      left<Failure, SessionSnapshot>(failure),
    );
  });
}
