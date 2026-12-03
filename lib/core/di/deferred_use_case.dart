import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';

/// A use case that is looked up only when it is called.
///
/// The router and the blocs are created when the app starts, before the local
/// database is open, but the use cases that read or write it need the open
/// database to be built. This wrapper lets them be created first and finds the
/// real use case in the container at the moment they are used.
///
/// If the use case is not available yet (the game has not started), it returns
/// a failure instead of throwing.
class DeferredUseCase<T, P> implements UseCase<T, P> {
  /// Creates the wrapper around [_resolve], which finds the real use case.
  const DeferredUseCase(this._resolve);

  final UseCase<T, P> Function() _resolve;

  @override
  Future<Either<Failure, T>> call(P params) async {
    final UseCase<T, P> useCase;
    try {
      useCase = _resolve();
      // Both the database opener and the container say "not ready yet" with a
      // StateError.
      // ignore: avoid_catching_errors
    } on StateError catch (error) {
      return left(
        UnexpectedFailure('The game has not started yet', cause: error),
      );
    }
    return useCase(params);
  }
}
