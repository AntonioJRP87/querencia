import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

/// A position on the map that is not a number (not finite), which can only
/// come from a mistake of whoever asks for the move.
class InvalidPositionFailure extends Failure {
  /// Creates the failure for the [position] that was given.
  const InvalidPositionFailure(this.position)
    : super('The position on the map is not a finite number');

  /// The position that was given.
  final MapPoint position;

  @override
  List<Object?> get props => [...super.props, position];
}
