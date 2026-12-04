import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/services/polygon_geometry.dart';

part 'footprint.freezed.dart';

/// What an object occupies on the ground, in tiles: the polygon of its
/// collision, or a circle around its base when it has no shape of its own.
@freezed
sealed class Footprint with _$Footprint {
  /// The area inside a polygon.
  const factory Footprint.polygon({required List<MapPoint> points}) =
      PolygonFootprint;

  /// The area inside a circle (a radius of 0 is a point).
  const factory Footprint.circle({
    required MapPoint centre,
    required double radius,
  }) = CircleFootprint;

  const Footprint._();

  /// The point of the footprint that is nearest to [from]: [from] itself if it
  /// is inside or on the edge. It is null for a polygon with no points, which
  /// occupies nothing.
  MapPoint? nearestPoint(MapPoint from) => switch (this) {
    PolygonFootprint(:final points) => _nearestOfPolygon(points, from),
    CircleFootprint(:final centre, :final radius) => _nearestOfCircle(
      centre,
      radius,
      from,
    ),
  };

  static MapPoint? _nearestOfPolygon(List<MapPoint> points, MapPoint from) {
    if (points.isEmpty) return null;
    if (points.length == 1) return points.first;
    if (polygonContains(points, from)) return from;
    MapPoint? best;
    var bestSquared = double.infinity;
    for (final (a, b) in polygonEdges(points)) {
      final q = closestPointOnSegment(a, b, from);
      final dx = q.x - from.x;
      final dy = q.y - from.y;
      final squared = dx * dx + dy * dy;
      if (squared < bestSquared) {
        bestSquared = squared;
        best = q;
      }
    }
    return best;
  }

  static MapPoint _nearestOfCircle(
    MapPoint centre,
    double radius,
    MapPoint from,
  ) {
    final dx = from.x - centre.x;
    final dy = from.y - centre.y;
    final distance = math.sqrt(dx * dx + dy * dy);
    if (distance <= radius) return from;
    final scale = radius / distance;
    return MapPoint(x: centre.x + dx * scale, y: centre.y + dy * scale);
  }
}
