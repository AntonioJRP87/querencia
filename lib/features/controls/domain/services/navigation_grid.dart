import 'dart:math' as math;
import 'dart:typed_data';

import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';

/// A grid of square cells over the walkable part of a map, where each cell
/// says whether an object with a round base can stand at its centre.
///
/// It is built once for a map and then used to search paths: asking a cell is
/// a lookup, not a collision check. The cells cover the [bounds] from their
/// corner; a cell is **free** when a circle of the radius of the object fits
/// at its centre inside the bounds and without overlapping any of the zones.
/// Touching is not overlapping, as for [CollisionResolver]: so a gap exactly
/// as wide as the circle is crossed.
///
/// A coarse grid can miss a gap that the circle would fit through: a cell of
/// `c` tiles only finds a gap that is at least `2 × radius + c` wide in the
/// worst case. With the cell of `radius` or less every gap that the circle
/// fits through is found.
class NavigationGrid {
  /// Builds the grid of [bounds] with cells of [cellSize] tiles, for an object
  /// whose base is a circle of [radius] tiles, around the blocked [shapes].
  NavigationGrid({
    required this.bounds,
    required this.cellSize,
    required this.radius,
    required List<CollisionShape> shapes,
  }) : columns = _count(bounds.width, cellSize),
       rows = _count(bounds.height, cellSize),
       _shapes = [
         for (final shape in shapes)
           if (shape.points.length >= 3) shape,
       ] {
    _boxes = [for (final shape in _shapes) _boxOf(shape)];
    _single = [
      for (final shape in _shapes) [shape],
    ];
    _free = Uint8List(columns * rows);
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        if (isPointFree(centerOf(column, row))) {
          _free[row * columns + column] = 1;
        }
      }
    }
  }

  /// Builds the grid of [map] with the cell of the rules: its limits, its
  /// blocked zones and the radius of its test object.
  factory NavigationGrid.forMap(WorldMap map, ControlsRules rules) =>
      NavigationGrid(
        bounds: map.bounds,
        cellSize: rules.pathCellTiles,
        radius: map.rules.testObjectRadius,
        shapes: map.blockedZones,
      );

  /// The limits of the grid, in tiles.
  final MapBounds bounds;

  /// The side of a cell, in tiles.
  final double cellSize;

  /// The radius of the circle that has to fit, in tiles.
  final double radius;

  /// Number of cells along `x`.
  final int columns;

  /// Number of cells along `y`.
  final int rows;

  final List<CollisionShape> _shapes;
  late final List<({double x0, double y0, double x1, double y1})> _boxes;
  late final List<List<CollisionShape>> _single;
  late final Uint8List _free;

  static const CollisionResolver _resolver = CollisionResolver();

  /// What less than the radius counts as overlapping, so that a circle that
  /// touches a zone with an error of the arithmetic is still free.
  static const double _tolerance = 1e-9;

  static int _count(double size, double cell) {
    // A tiny error of the division must not add a cell.
    return (size / cell - 1e-9).ceil().clamp(1, 1 << 30);
  }

  /// The centre of the cell at [column] and [row], in tiles.
  MapPoint centerOf(int column, int row) => MapPoint(
    x: bounds.x0 + (column + 0.5) * cellSize,
    y: bounds.y0 + (row + 0.5) * cellSize,
  );

  /// The cell that holds [point] as `(column, row)`, or null if the point is
  /// outside the bounds. The sides on the far end belong to the last cell.
  (int, int)? cellOf(MapPoint point) {
    if (!bounds.contains(point)) return null;
    final column = ((point.x - bounds.x0) / cellSize).floor().clamp(
      0,
      columns - 1,
    );
    final row = ((point.y - bounds.y0) / cellSize).floor().clamp(0, rows - 1);
    return (column, row);
  }

  /// Whether the cell at [column] and [row] is free; false outside the grid.
  bool isFree(int column, int row) {
    if (column < 0 || row < 0 || column >= columns || row >= rows) {
      return false;
    }
    return _free[row * columns + column] == 1;
  }

  /// The number of the cell at [column] and [row], which names it in the sets
  /// that [reachableFrom] gives.
  int indexOf(int column, int row) => row * columns + column;

  /// The cells that can be reached from the cell at [column] and [row], by
  /// steps to the eight neighbours that are free (a diagonal step needs the
  /// two cells at its sides to be free too, the same rule as the search of
  /// paths), as their numbers. The cell where it starts is always in it, free
  /// or not: the object is already there.
  Set<int> reachableFrom(int column, int row) {
    final reached = <int>{indexOf(column, row)};
    final queue = <int>[indexOf(column, row)];
    for (var head = 0; head < queue.length; head++) {
      final c = queue[head] % columns;
      final r = queue[head] ~/ columns;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          if (dx == 0 && dy == 0) continue;
          if (!isFree(c + dx, r + dy)) continue;
          if (dx != 0 && dy != 0 && !(isFree(c + dx, r) && isFree(c, r + dy))) {
            continue;
          }
          if (reached.add(indexOf(c + dx, r + dy))) {
            queue.add(indexOf(c + dx, r + dy));
          }
        }
      }
    }
    return reached;
  }

  /// The free place that is nearest to [target]: the point itself if a circle
  /// fits there; otherwise the point brought inside the bounds or out of the
  /// zones; and, if that does not fit either, the centre of the nearest free
  /// cell. It is null only if no cell is free.
  MapPoint? nearestFreePoint(MapPoint target) {
    if (isPointFree(target)) return target;

    final inside = _insideBounds(target);
    if (isPointFree(inside)) return inside;

    final pushed = _resolver.pushOut(inside, radius, _shapes);
    if (pushed != null) {
      final brought = _insideBounds(pushed);
      if (isPointFree(brought)) return brought;
    }

    MapPoint? best;
    var bestDistance = double.infinity;
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        if (!isFree(column, row)) continue;
        final centre = centerOf(column, row);
        final dx = centre.x - target.x;
        final dy = centre.y - target.y;
        final distance = dx * dx + dy * dy;
        // Cells are visited by rows and then by columns, so on a tie the
        // first one has the lower y and then the lower x.
        if (distance < bestDistance - 1e-12) {
          best = centre;
          bestDistance = distance;
        }
      }
    }
    return best;
  }

  /// [point] moved, if it needs it, so that a circle at it is inside the
  /// bounds.
  MapPoint _insideBounds(MapPoint point) {
    double limit(double value, double from, double to) {
      final low = from + radius;
      final high = to - radius;
      if (high < low) return (from + to) / 2;
      return value.clamp(low, high);
    }

    return MapPoint(
      x: limit(point.x, bounds.x0, bounds.x1),
      y: limit(point.y, bounds.y0, bounds.y1),
    );
  }

  /// Whether a circle of the radius of the grid fits at [point]: inside the
  /// bounds and clear of every zone.
  bool isPointFree(MapPoint point) {
    if (point.x < bounds.x0 + radius - _tolerance ||
        point.x > bounds.x1 - radius + _tolerance ||
        point.y < bounds.y0 + radius - _tolerance ||
        point.y > bounds.y1 - radius + _tolerance) {
      return false;
    }
    final reach = radius - _tolerance;
    for (var i = 0; i < _shapes.length; i++) {
      final box = _boxes[i];
      if (point.x < box.x0 - reach ||
          point.x > box.x1 + reach ||
          point.y < box.y0 - reach ||
          point.y > box.y1 + reach) {
        continue;
      }
      if (_resolver.overlaps(point, reach, _single[i])) return false;
    }
    return true;
  }

  /// Whether the circle can go in a straight line from [from] to [to] without
  /// leaving the bounds or touching a zone.
  ///
  /// The line is checked point by point, closer together than half the radius,
  /// so no zone can be jumped however thin it is. [from] itself is not judged:
  /// the object is already there, wherever the resolver left it.
  bool segmentIsFree(MapPoint from, MapPoint to) {
    final dx = to.x - from.x;
    final dy = to.y - from.y;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length == 0) return true;
    final steps = (length / (radius / 2)).ceil();
    for (var i = 1; i <= steps; i++) {
      final t = i / steps;
      if (!isPointFree(MapPoint(x: from.x + dx * t, y: from.y + dy * t))) {
        return false;
      }
    }
    return true;
  }

  ({double x0, double y0, double x1, double y1}) _boxOf(CollisionShape shape) {
    var x0 = shape.points.first.x;
    var x1 = x0;
    var y0 = shape.points.first.y;
    var y1 = y0;
    for (final p in shape.points) {
      if (p.x < x0) x0 = p.x;
      if (p.x > x1) x1 = p.x;
      if (p.y < y0) y0 = p.y;
      if (p.y > y1) y1 = p.y;
    }
    return (x0: x0, y0: y0, x1: x1, y1: y1);
  }
}
