import 'dart:math' as math;

import 'package:querencia/features/controls/domain/entities/route_step.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

/// Walks a route one step at a time.
///
/// A step goes towards the next point of the route as far as it is asked, and
/// **never past it**: if the distance of the step is more than what is left to
/// the point, the step ends at the point and the rest of the distance is not
/// used. That is what keeps a long step (a slow frame) from cutting a corner of
/// the route, because the move that follows is a straight line from where the
/// object is to where the step ends.
///
/// It keeps no state: the route that is left comes back in the step, and is
/// given again in the next one.
class RouteFollower {
  /// Creates the follower.
  const RouteFollower();

  /// How near to a point counts as being at it.
  static const double _here = 1e-9;

  /// The step of [distance] tiles from [position] along [waypoints].
  ///
  /// Points where the object already is are left behind. A distance that is
  /// not above 0 (or is not a number) moves nothing.
  RouteStep advance({
    required MapPoint position,
    required List<MapPoint> waypoints,
    required double distance,
  }) {
    final remaining = List<MapPoint>.of(waypoints);
    while (remaining.isNotEmpty && _length(position, remaining.first) < _here) {
      remaining.removeAt(0);
    }
    if (remaining.isEmpty) {
      return RouteStep(target: position, remaining: const [], arrived: true);
    }
    if (!(distance > 0)) {
      return RouteStep(target: position, remaining: remaining, arrived: false);
    }

    final next = remaining.first;
    final left = _length(position, next);
    if (distance >= left) {
      remaining.removeAt(0);
      return RouteStep(
        target: next,
        remaining: remaining,
        arrived: remaining.isEmpty,
      );
    }
    final share = distance / left;
    return RouteStep(
      target: MapPoint(
        x: position.x + (next.x - position.x) * share,
        y: position.y + (next.y - position.y) * share,
      ),
      remaining: remaining,
      arrived: false,
    );
  }

  double _length(MapPoint a, MapPoint b) {
    final dx = a.x - b.x;
    final dy = a.y - b.y;
    return math.sqrt(dx * dx + dy * dy);
  }
}
