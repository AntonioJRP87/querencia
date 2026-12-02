import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';

/// What the game remembers about the player: the last played time and
/// whether a game is saved.
class GetSessionSnapshot implements UseCase<SessionSnapshot, NoParams> {
  /// Creates the use case.
  const GetSessionSnapshot(this._repository);

  final SessionRepository _repository;

  @override
  Future<Either<Failure, SessionSnapshot>> call(NoParams params) =>
      _repository.getSnapshot();
}
