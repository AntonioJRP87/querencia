import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

/// A touch that is outside the map. It is not an error to show to anyone: the
/// touch is simply ignored.
class OutsideMapFailure extends Failure {
  /// Creates the failure for the [point] that was touched.
  const OutsideMapFailure(this.point) : super('The touch is outside the map');

  /// The point that was touched, in tiles.
  final MapPoint point;

  @override
  List<Object?> get props => [...super.props, point];
}

/// There is no way to go to a place, or to any place near it: the object is in
/// a spot where it cannot move, or outside the part of the map where it can.
class NoPathFailure extends Failure {
  /// Creates the failure for the path from [from] to what was touched,
  /// [tapped].
  const NoPathFailure({required this.from, required this.tapped})
    : super('There is no path to the place that was touched');

  /// Where the object was.
  final MapPoint from;

  /// What was touched.
  final MapPoint tapped;

  @override
  List<Object?> get props => [...super.props, from, tapped];
}
