import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';

/// A `HasSavedGame` whose answer is set by the test, and that counts its calls.
class FakeHasSavedGame implements UseCase<bool, NoParams> {
  /// Creates a fake that answers [saved], or fails with [failure].
  FakeHasSavedGame({this.saved = true, this.failure});

  /// Whether there is a saved game.
  bool saved;

  /// When set, the use case fails with it instead of answering.
  Failure? failure;

  /// How many times the use case was called.
  int calls = 0;

  @override
  Future<Either<Failure, bool>> call(NoParams params) async {
    calls++;
    final error = failure;
    return error == null ? right(saved) : left(error);
  }
}
