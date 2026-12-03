import 'dart:math' as math;

import 'package:querencia/features/map/domain/entities/map_point.dart';

/// The closest point to [p] on the segment from [a] to [b].
///
/// Beyond an end it is that end, and a segment that is a single point gives
/// that point.
MapPoint closestPointOnSegment(MapPoint a, MapPoint b, MapPoint p) {
  final dx = b.x - a.x;
  final dy = b.y - a.y;
  final lengthSquared = dx * dx + dy * dy;
  if (lengthSquared < 1e-18) return a;

  final t = (((p.x - a.x) * dx + (p.y - a.y) * dy) / lengthSquared).clamp(
    0.0,
    1.0,
  );
  return MapPoint(x: a.x + t * dx, y: a.y + t * dy);
}

/// Whether [p] is inside [polygon] (a polygon of fewer than three points
/// contains nothing). The polygon may have notches.
bool polygonContains(List<MapPoint> polygon, MapPoint p) {
  if (polygon.length < 3) return false;

  var inside = false;
  var previous = polygon.last;
  for (final current in polygon) {
    final crosses = (current.y > p.y) != (previous.y > p.y);
    if (crosses) {
      final xAtHeight =
          (previous.x - current.x) *
              (p.y - current.y) /
              (previous.y - current.y) +
          current.x;
      if (p.x < xAtHeight) inside = !inside;
    }
    previous = current;
  }
  return inside;
}

/// The sides of [polygon], each one as a pair of corners, closing the polygon
/// with the side from the last corner to the first.
Iterable<(MapPoint, MapPoint)> polygonEdges(List<MapPoint> polygon) sync* {
  if (polygon.length < 2) return;
  for (var i = 0; i < polygon.length; i++) {
    yield (polygon[i], polygon[(i + 1) % polygon.length]);
  }
}

/// How far [p] is from the border of [polygon], from inside or from outside.
///
/// It is infinity for a polygon without sides.
double distanceToBoundary(List<MapPoint> polygon, MapPoint p) {
  var best = double.infinity;
  for (final (a, b) in polygonEdges(polygon)) {
    final q = closestPointOnSegment(a, b, p);
    best = math.min(best, math.sqrt(_squaredDistance(p, q)));
  }
  return best;
}

double _squaredDistance(MapPoint a, MapPoint b) {
  final dx = a.x - b.x;
  final dy = a.y - b.y;
  return dx * dx + dy * dy;
}
