import 'package:querencia/core/errors/failure.dart';

/// A simulated absence was asked for with a number of days that makes no
/// sense: it has to be at least one.
class InvalidAbsenceFailure extends Failure {
  /// Creates the failure for the [days] that were asked for.
  const InvalidAbsenceFailure(this.days)
    : super('The days of a simulated absence must be at least one');

  /// The number of days that was asked for.
  final int days;

  @override
  List<Object?> get props => [...super.props, days];
}
