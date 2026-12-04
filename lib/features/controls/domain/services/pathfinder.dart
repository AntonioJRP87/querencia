import 'dart:math' as math;
import 'dart:typed_data';

import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

/// Looks for the shortest way between two points of a map, round the blocked
/// zones, with the grid of [NavigationGrid].
///
/// The search is A* over the cells, eight neighbours each, and a diagonal step
/// is only taken when the two cells at its sides are free too, so a path never
/// squeezes through a corner where two zones touch. The way through the cells
/// is then **pulled tight**: from each point it goes straight to the furthest
/// point of the way that it can reach in a line, so the result has the few
/// turns that the zones force and is as short as the grid lets it be.
///
/// It does not read any clock and it keeps no state: the same grid and points
/// give the same path.
class Pathfinder {
  /// Creates the pathfinder.
  const Pathfinder();

  static const double _diagonal = math.sqrt2;

  /// The points to go through to get from [from] to [to], the last being [to]
  /// itself; an empty list if they are the same point.
  ///
  /// It is null when there is no way: [to] is not a place where the circle
  /// fits (outside the bounds, inside or too near a zone), [from] is outside
  /// the bounds, or the zones leave no gap wide enough between them.
  List<MapPoint>? find(NavigationGrid grid, MapPoint from, MapPoint to) {
    final start = grid.cellOf(from);
    if (start == null || !grid.isPointFree(to)) return null;
    final goal = grid.cellOf(to)!;
    if (from.x == to.x && from.y == to.y) return const [];

    final cells = _search(grid, start, goal);
    if (cells == null) return null;

    // The points of the way: where it starts, the centre of every cell it goes
    // through that is free (the grid only knows that the line between the
    // centres of free cells is clear) and where it ends. A centre of the
    // first or the last cell that is not free is left out: it is where the
    // object already is or where it has been asked to go.
    final way = <MapPoint>[from];
    if (cells.length > 1) {
      for (final cell in cells) {
        final column = cell % grid.columns;
        final row = cell ~/ grid.columns;
        if (grid.isFree(column, row)) way.add(grid.centerOf(column, row));
      }
    }
    way.add(to);
    return _pullTight(grid, way);
  }

  /// A* from [start] to [goal]: the cells of the way, both included, or null.
  /// The start and the goal count as walkable whatever they are.
  List<int>? _search(NavigationGrid grid, (int, int) start, (int, int) goal) {
    final columns = grid.columns;
    final total = columns * grid.rows;
    final startIndex = start.$2 * columns + start.$1;
    final goalIndex = goal.$2 * columns + goal.$1;

    final cost = Float64List(total)..fillRange(0, total, double.infinity);
    final from = Int32List(total)..fillRange(0, total, -1);
    final closed = Uint8List(total);
    final open = _Heap();

    double heuristic(int column, int row) {
      final dx = (column - goal.$1).abs();
      final dy = (row - goal.$2).abs();
      return (dx + dy) + (_diagonal - 2) * math.min(dx, dy);
    }

    cost[startIndex] = 0;
    open.add(
      _Entry(
        startIndex,
        heuristic(start.$1, start.$2),
        heuristic(start.$1, start.$2),
      ),
    );

    while (open.isNotEmpty) {
      final current = open.removeFirst();
      final index = current.index;
      if (closed[index] == 1) continue;
      closed[index] = 1;
      if (index == goalIndex) return _unwind(from, goalIndex);

      final column = index % columns;
      final row = index ~/ columns;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          if (dx == 0 && dy == 0) continue;
          final nc = column + dx;
          final nr = row + dy;
          final next = nr * columns + nc;
          if (nc < 0 || nr < 0 || nc >= columns || nr >= grid.rows) continue;
          if (closed[next] == 1) continue;
          if (next != goalIndex && !grid.isFree(nc, nr)) continue;
          if (dx != 0 &&
              dy != 0 &&
              !(grid.isFree(column + dx, row) &&
                  grid.isFree(column, row + dy))) {
            continue;
          }
          final step = dx != 0 && dy != 0 ? _diagonal : 1.0;
          final candidate = cost[index] + step;
          if (candidate < cost[next]) {
            cost[next] = candidate;
            from[next] = index;
            final h = heuristic(nc, nr);
            open.add(_Entry(next, candidate + h, h));
          }
        }
      }
    }
    return null;
  }

  List<int> _unwind(Int32List from, int goalIndex) {
    final cells = <int>[];
    for (var i = goalIndex; i != -1; i = from[i]) {
      cells.add(i);
    }
    return cells.reversed.toList();
  }

  /// The way with every point that is not needed taken out: from each point
  /// it goes to the furthest one that it sees in a line. Each step to the next
  /// point of the way is always kept, so a way that the grid found is never
  /// lost.
  List<MapPoint> _pullTight(NavigationGrid grid, List<MapPoint> way) {
    final tight = <MapPoint>[];
    var at = 0;
    while (at < way.length - 1) {
      var next = way.length - 1;
      while (next > at + 1 && !grid.segmentIsFree(way[at], way[next])) {
        next--;
      }
      tight.add(way[next]);
      at = next;
    }
    return tight;
  }
}

/// A cell waiting in the open list: ordered by its estimated cost, then by how
/// near it is to the goal, then by its number, so that the search does not
/// depend on the order that cells were added.
class _Entry implements Comparable<_Entry> {
  _Entry(this.index, this.estimate, this.remaining);

  final int index;
  final double estimate;
  final double remaining;

  @override
  int compareTo(_Entry other) {
    final byEstimate = estimate.compareTo(other.estimate);
    if (byEstimate != 0) return byEstimate;
    final byRemaining = remaining.compareTo(other.remaining);
    if (byRemaining != 0) return byRemaining;
    return index.compareTo(other.index);
  }
}

/// A binary heap of [_Entry], the smallest first.
class _Heap {
  final List<_Entry> _items = [];

  bool get isNotEmpty => _items.isNotEmpty;

  void add(_Entry entry) {
    _items.add(entry);
    var child = _items.length - 1;
    while (child > 0) {
      final parent = (child - 1) ~/ 2;
      if (_items[child].compareTo(_items[parent]) >= 0) break;
      _swap(child, parent);
      child = parent;
    }
  }

  _Entry removeFirst() {
    final first = _items.first;
    final last = _items.removeLast();
    if (_items.isNotEmpty) {
      _items[0] = last;
      var parent = 0;
      while (true) {
        final left = 2 * parent + 1;
        final right = left + 1;
        var smallest = parent;
        if (left < _items.length &&
            _items[left].compareTo(_items[smallest]) < 0) {
          smallest = left;
        }
        if (right < _items.length &&
            _items[right].compareTo(_items[smallest]) < 0) {
          smallest = right;
        }
        if (smallest == parent) break;
        _swap(parent, smallest);
        parent = smallest;
      }
    }
    return first;
  }

  void _swap(int a, int b) {
    final value = _items[a];
    _items[a] = _items[b];
    _items[b] = value;
  }
}
