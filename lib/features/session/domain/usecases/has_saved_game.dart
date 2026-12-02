import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';

/// Whether the player has a saved game.
class HasSavedGame implements UseCase<bool, NoParams> {
  /// Creates the use case.
  const HasSavedGame(this._repository);

  final SessionRepository _repository;

  @override
  Future<Either<Failure, bool>> call(NoParams params) async {
    final read = await _repository.getSnapshot();
    return read.map((snapshot) => snapshot.hasSavedGame);
  }
}
