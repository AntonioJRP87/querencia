import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';

/// A game rule that takes [P] and returns [T], or a [Failure].
///
/// Implementations never throw towards presentation.
// A named single-method contract is the point: Blocs and tests depend on it.
// ignore: one_member_abstracts
abstract interface class UseCase<T, P> {
  /// Runs the use case.
  Future<Either<Failure, T>> call(P params);
}

/// Parameters of a use case that needs no input.
class NoParams extends Equatable {
  /// Creates empty parameters.
  const NoParams();

  @override
  List<Object?> get props => [];
}
