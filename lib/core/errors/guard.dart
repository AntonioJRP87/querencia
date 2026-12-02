import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';

/// Runs [body] and turns any exception into a `Left` that is also logged.
///
/// Data layer code wraps its calls with this function so that no use case
/// throws towards presentation. [onError] chooses the [Failure] type; by
/// default it is an [UnexpectedFailure].
Future<Either<Failure, T>> guard<T>(
  Future<T> Function() body, {
  required AppLogger logger,
  Failure Function(Object error, StackTrace stackTrace)? onError,
}) async {
  try {
    return right(await body());
  } on Object catch (error, stackTrace) {
    final failure =
        onError?.call(error, stackTrace) ??
        UnexpectedFailure(error.toString(), cause: error);
    logger.error(failure.message, error: error, stackTrace: stackTrace);
    return left(failure);
  }
}
