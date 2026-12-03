import 'package:querencia/features/controls/domain/entities/map_path.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/controls/domain/services/pathfinder.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';

/// Decides where the player really goes when a place of the map is touched,
/// and the way to it.
///
/// - A touch on a **free point that can be reached** is the destination as it
///   was touched.
/// - A touch **on an object** goes beside the object, to the free point that
///   is nearest to its base, whatever the point where its image was touched:
///   that way the object is in front of the player when it arrives.
/// - A touch on a point that is **inside a zone or too near it** goes to the
///   free point that is nearest to it.
/// - If that point cannot be reached either (it is walled in, or outside the
///   part of the map where objects walk), the destination is the centre of
///   the nearest cell that can be reached.
///
/// When two points are as near, the one with the lower `y` wins, and then the
/// one with the lower `x`: the answer does not depend on the order of anything.
class DestinationResolver {
  /// Creates the resolver.
  const DestinationResolver({
    this.pathfinder = const Pathfinder(),
    this.collisions = const CollisionResolver(),
  });

  /// What looks for the way.
  final Pathfinder pathfinder;

  /// What knows how to take a point out of the zones.
  final CollisionResolver collisions;

  /// The path to where the player goes when [tapped] is touched, from [from].
  ///
  /// [objectBase] is the base of the object that was touched, if one was.
  /// [zones] are what blocks, the same that [grid] was made with. The result
  /// is null if there is no place to go: [from] is outside the grid, or it is
  /// in a spot where not even its own surroundings are free.
  MapPath? resolve({
    required NavigationGrid grid,
    required List<CollisionShape> zones,
    required MapPoint from,
    required MapPoint tapped,
    MapPoint? objectBase,
  }) {
    final start = grid.cellOf(from);
    if (start == null) return null;

    // First the points that are the touch or the nearest free point to it or
    // to the object, as long as there is a way to them.
    final objective = objectBase ?? tapped;
    final candidates = <MapPoint>[
      if (objectBase == null) tapped,
      ?collisions.pushOut(objective, grid.radius, zones),
    ];
    final tried = <MapPoint>[];
    for (final candidate in candidates) {
      if (tried.contains(candidate)) continue;
      tried.add(candidate);
      final way = pathfinder.find(grid, from, candidate);
      if (way != null) return MapPath(waypoints: way, destination: candidate);
    }

    // Then the nearest place that can be reached at all.
    final centre = _nearestReachable(grid, start, objective);
    if (centre == null) return null;
    final way = pathfinder.find(grid, from, centre);
    return way == null ? null : MapPath(waypoints: way, destination: centre);
  }

  /// The centre of the free cell, among those that can be reached from
  /// [start], that is nearest to [objective]; null if there is none.
  MapPoint? _nearestReachable(
    NavigationGrid grid,
    (int, int) start,
    MapPoint objective,
  ) {
    MapPoint? best;
    var bestDistance = double.infinity;
    for (final index in grid.reachableFrom(start.$1, start.$2)) {
      final column = index % grid.columns;
      final row = index ~/ grid.columns;
      if (!grid.isFree(column, row)) continue;
      final centre = grid.centerOf(column, row);
      final dx = centre.x - objective.x;
      final dy = centre.y - objective.y;
      final distance = dx * dx + dy * dy;
      final better =
          distance < bestDistance - 1e-12 ||
          (distance <= bestDistance + 1e-12 &&
              best != null &&
              _before(centre, best));
      if (best == null || better) {
        best = centre;
        bestDistance = distance;
      }
    }
    return best;
  }

  /// Whether [a] comes before [b]: lower `y`, then lower `x`.
  bool _before(MapPoint a, MapPoint b) =>
      a.y < b.y || (a.y == b.y && a.x < b.x);
}
