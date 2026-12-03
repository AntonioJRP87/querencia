import 'dart:math' as math;

import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/services/polygon_geometry.dart';

/// The rules of the blocked zones of a map, for an object with a round base.
///
/// An object is a circle (its base) and a blocked zone is a polygon, all in
/// tiles. This class knows when they overlap and how to move the circle out of
/// the zones; walking towards a target step by step is built on top of it.
class CollisionResolver {
  /// Creates a resolver. [epsilon] is the small gap left between the circle
  /// and a zone it was pushed out of, so that it does not touch it; at most
  /// [maxPasses] times a circle is pushed out of one zone into another before
  /// giving up.
  const CollisionResolver({this.epsilon = 1e-6, this.maxPasses = 4});

  /// Gap, in tiles, left between the circle and the zone it comes out of.
  final double epsilon;

  /// Most pushes tried before deciding that there is no way out.
  final int maxPasses;

  /// Whether the circle of [radius] around [center] overlaps any of [shapes].
  ///
  /// Touching a zone with the edge of the circle is not overlapping it. A
  /// shape of fewer than three points blocks nothing.
  bool overlaps(MapPoint center, double radius, List<CollisionShape> shapes) {
    for (final shape in shapes) {
      if (_overlaps(center, radius, shape)) return true;
    }
    return false;
  }

  /// The position, nearest to [center], where the circle of [radius] is out of
  /// every one of [shapes]; [center] itself if it already is.
  ///
  /// Zones that overlap work as one: the circle comes out through the side
  /// that leaves it free of all of them. If there is no way out, because the
  /// circle is walled in or in a gap narrower than itself, it returns null.
  MapPoint? pushOut(
    MapPoint center,
    double radius,
    List<CollisionShape> shapes,
  ) {
    var position = center;
    for (var pass = 0; pass < maxPasses; pass++) {
      final blocking = [
        for (final shape in shapes)
          if (_overlaps(position, radius, shape)) shape,
      ];
      if (blocking.isEmpty) return position;

      final exits = <MapPoint>[
        for (final shape in blocking) ..._exits(position, radius, shape),
      ]..sort(_nearestFirst(position));
      if (exits.isEmpty) return null;

      for (final exit in exits) {
        if (!overlaps(exit, radius, shapes)) return exit;
      }
      // Every way out leads into another zone: go to the nearest one and try
      // again from there.
      position = exits.first;
    }
    return overlaps(position, radius, shapes) ? null : position;
  }

  bool _overlaps(MapPoint center, double radius, CollisionShape shape) {
    final points = shape.points;
    if (points.length < 3) return false;
    return polygonContains(points, center) ||
        distanceToBoundary(points, center) < radius;
  }

  /// The positions at which the circle would be out of [shape], one through
  /// every side that it reaches (from inside, through every side).
  Iterable<MapPoint> _exits(
    MapPoint center,
    double radius,
    CollisionShape shape,
  ) sync* {
    final points = shape.points;
    final inside = polygonContains(points, center);
    for (final (a, b) in polygonEdges(points)) {
      final q = closestPointOnSegment(a, b, center);
      final distance = math.sqrt(_squaredDistance(center, q));
      if (!inside && distance >= radius) continue;

      final (dx, dy) = distance > 1e-12
          ? (
              (inside ? q.x - center.x : center.x - q.x) / distance,
              (inside ? q.y - center.y : center.y - q.y) / distance,
            )
          : _outwardNormal(a, b, points);
      yield MapPoint(
        x: q.x + dx * (radius + epsilon),
        y: q.y + dy * (radius + epsilon),
      );
    }
  }

  /// The unit vector perpendicular to the side from [a] to [b] that points
  /// out of [polygon].
  (double, double) _outwardNormal(
    MapPoint a,
    MapPoint b,
    List<MapPoint> polygon,
  ) {
    final length = math.sqrt(_squaredDistance(a, b));
    final nx = length < 1e-12 ? 1.0 : (b.y - a.y) / length;
    final ny = length < 1e-12 ? 0.0 : -(b.x - a.x) / length;
    final middle = MapPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2);
    final probe = MapPoint(x: middle.x + nx * 1e-4, y: middle.y + ny * 1e-4);
    return polygonContains(polygon, probe) ? (-nx, -ny) : (nx, ny);
  }

  /// Orders positions by their distance to [from]; equal distances by their
  /// `y` and then their `x`, so that the result does not depend on the order
  /// of the zones.
  int Function(MapPoint, MapPoint) _nearestFirst(MapPoint from) => (a, b) {
    final da = math.sqrt(_squaredDistance(from, a));
    final db = math.sqrt(_squaredDistance(from, b));
    if ((da - db).abs() > 1e-9) return da.compareTo(db);
    final byY = a.y.compareTo(b.y);
    return byY != 0 ? byY : a.x.compareTo(b.x);
  };

  double _squaredDistance(MapPoint a, MapPoint b) {
    final dx = a.x - b.x;
    final dy = a.y - b.y;
    return dx * dx + dy * dy;
  }
}
