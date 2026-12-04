import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/controls/domain/services/pathfinder.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/entities/walkable_area.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';

void main() {
  const radius = 0.25;
  const pathfinder = Pathfinder();

  /// A room of 8 × 5 tiles. A wall that is not at its sides leaves room to go
  /// round below it, and none above if it is 0.5 from the side (a circle of
  /// 0.5 does not fit between the wall and the side).
  const room = MapBounds(x0: 0, y0: 0, x1: 8, y1: 5);

  CollisionShape rectangle(double x1, double y1, double x2, double y2) =>
      CollisionShape(
        points: [
          MapPoint(x: x1, y: y1),
          MapPoint(x: x2, y: y1),
          MapPoint(x: x2, y: y2),
          MapPoint(x: x1, y: y2),
        ],
      );

  NavigationGrid gridOf(
    List<CollisionShape> shapes, {
    MapBounds bounds = const MapBounds(x0: 0, y0: 0, x1: 8, y1: 4),
  }) => NavigationGrid(
    bounds: bounds,
    cellSize: 0.5,
    radius: radius,
    shapes: shapes,
  );

  double distance(MapPoint a, MapPoint b) =>
      math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

  double lengthOf(MapPoint from, List<MapPoint> path) {
    var total = 0.0;
    var last = from;
    for (final point in path) {
      total += distance(last, point);
      last = point;
    }
    return total;
  }

  /// The height `y` at which the path (a line from [from] through [path])
  /// is at [x].
  double heightAt(MapPoint from, List<MapPoint> path, double x) {
    var last = from;
    for (final point in path) {
      final low = math.min(last.x, point.x);
      final high = math.max(last.x, point.x);
      if (x >= low && x <= high && point.x != last.x) {
        return last.y + (point.y - last.y) * (x - last.x) / (point.x - last.x);
      }
      last = point;
    }
    fail('the path does not go by x = $x: $path');
  }

  /// The path never goes through a zone, and every segment of it is free.
  void expectClear(NavigationGrid grid, MapPoint from, List<MapPoint> path) {
    var last = from;
    for (final point in path) {
      expect(
        grid.segmentIsFree(last, point),
        isTrue,
        reason: '$last -> $point',
      );
      last = point;
    }
  }

  group('in free space', () {
    test('goes straight to the point', () {
      final grid = gridOf(const []);
      const from = MapPoint(x: 1, y: 1);
      const to = MapPoint(x: 7, y: 3);

      final path = pathfinder.find(grid, from, to);

      expect(path, [to]);
    });

    test('the length of a straight path is the distance', () {
      final grid = gridOf(const []);
      const from = MapPoint(x: 1, y: 1);
      const to = MapPoint(x: 7, y: 3);

      final path = pathfinder.find(grid, from, to)!;

      expect(lengthOf(from, path), closeTo(distance(from, to), 1e-9));
    });

    test('the same point is no path at all', () {
      final grid = gridOf(const []);
      const point = MapPoint(x: 2, y: 2);

      expect(pathfinder.find(grid, point, point), isEmpty);
    });

    test('a point in the same cell is a single step', () {
      final grid = gridOf(const []);

      final path = pathfinder.find(
        grid,
        const MapPoint(x: 2.1, y: 2.1),
        const MapPoint(x: 2.3, y: 2.4),
      );

      expect(path, [const MapPoint(x: 2.3, y: 2.4)]);
    });

    test('is the same every time it is asked', () {
      final grid = gridOf([rectangle(3, 0.5, 4, 3.5)], bounds: room);
      const from = MapPoint(x: 1, y: 2);
      const to = MapPoint(x: 6, y: 2);

      final first = pathfinder.find(grid, from, to);

      expect(first, isNotNull);
      expect(pathfinder.find(grid, from, to), first);
    });
  });

  group('around an obstacle', () {
    // A wall of 1 × 3 tiles in the middle of a room of 8 × 5.
    final wall = rectangle(3, 0.5, 4, 3.5);

    test('goes round it and is longer than the straight line', () {
      final grid = gridOf([wall], bounds: room);
      const from = MapPoint(x: 1, y: 2);
      const to = MapPoint(x: 6, y: 2);

      final path = pathfinder.find(grid, from, to)!;

      expect(path.length, greaterThan(1));
      expect(path.last, to);
      expect(lengthOf(from, path), greaterThan(5));
      expectClear(grid, from, path);
    });

    test('is no more than 5 % longer than the shortest way', () {
      final grid = gridOf([wall], bounds: room);
      const from = MapPoint(x: 1, y: 2);
      const to = MapPoint(x: 6, y: 2);

      final path = pathfinder.find(grid, from, to)!;

      // The shortest way for the centre of the circle goes at 0.25 from the
      // corners: from (1, 2) to (2.75, 3.75), along to (4.25, 3.75) and down
      // to (6, 2), a little less than 6.45 with the corners rounded.
      expect(lengthOf(from, path), lessThanOrEqualTo(6.45 * 1.05));
    });

    test('a point right behind the wall is reached', () {
      final grid = gridOf([wall], bounds: room);

      final path = pathfinder.find(
        grid,
        const MapPoint(x: 2.5, y: 2),
        const MapPoint(x: 4.5, y: 2),
      );

      expect(path, isNotNull);
    });

    test('goes the other way when it is shorter', () {
      final grid = gridOf([rectangle(3, 1, 4, 4)]);
      const from = MapPoint(x: 1, y: 3);
      const to = MapPoint(x: 6, y: 3);

      final path = pathfinder.find(grid, from, to)!;

      // The wall touches the lower side; the only way is over its top, at y <
      // 0.75.
      expect(path.any((p) => p.y < 0.76), isTrue);
      expectClear(grid, from, path);
    });

    test('does not cross a wall that is very thin', () {
      final grid = gridOf([rectangle(4, 0, 4.02, 4)]);

      final path = pathfinder.find(
        grid,
        const MapPoint(x: 1, y: 2),
        const MapPoint(x: 7, y: 2),
      );

      expect(path, isNull);
    });
  });

  group('through a narrow gap', () {
    // Two walls with a gap of one tile at the middle; a circle of 0.5 fits.
    final walls = [rectangle(3.5, 0, 4, 1.5), rectangle(3.5, 2.5, 4, 4)];

    test('goes through it when the circle fits', () {
      final grid = gridOf(walls);
      const from = MapPoint(x: 1, y: 3);
      const to = MapPoint(x: 6, y: 1);

      final path = pathfinder.find(grid, from, to)!;

      expectClear(grid, from, path);
      // Where the path is when it goes by the walls, at the middle of them.
      final crossing = heightAt(from, path, 3.75);
      expect(
        crossing,
        inInclusiveRange(1.74, 2.26),
        reason: 'it has to go through the gap: $path',
      );
    });

    test('has no way when the gap is narrower than the circle', () {
      // A gap of 0.4 does not take a circle of 0.5.
      final grid = gridOf([
        rectangle(3.5, 0, 4, 1.8),
        rectangle(3.5, 2.2, 4, 4),
      ]);

      expect(
        pathfinder.find(
          grid,
          const MapPoint(x: 1, y: 3),
          const MapPoint(x: 6, y: 1),
        ),
        isNull,
      );
    });

    test('has no way through a corner where two walls only touch', () {
      final grid = gridOf(
        [rectangle(2, 0, 3, 2), rectangle(3, 2, 4, 4)],
        bounds: const MapBounds(x0: 0, y0: 0, x1: 6, y1: 4),
      );

      expect(
        pathfinder.find(
          grid,
          const MapPoint(x: 1, y: 1),
          const MapPoint(x: 5, y: 3),
        ),
        isNull,
      );
    });
  });

  group('with no way', () {
    test('a point that is walled in is not reached', () {
      // A ring of walls round (6, 2).
      final grid = gridOf([
        rectangle(5, 1, 7, 1.2),
        rectangle(5, 2.8, 7, 3),
        rectangle(5, 1, 5.2, 3),
        rectangle(6.8, 1, 7, 3),
      ]);

      expect(
        pathfinder.find(
          grid,
          const MapPoint(x: 1, y: 2),
          const MapPoint(x: 6, y: 2),
        ),
        isNull,
      );
    });

    test('a point inside a zone is not a destination', () {
      final grid = gridOf([rectangle(3, 1, 4, 3)]);

      expect(
        pathfinder.find(
          grid,
          const MapPoint(x: 1, y: 2),
          const MapPoint(x: 3.5, y: 2),
        ),
        isNull,
      );
    });

    test('a point too near a zone for the circle is not a destination', () {
      final grid = gridOf([rectangle(3, 1, 4, 3)]);

      expect(
        pathfinder.find(
          grid,
          const MapPoint(x: 1, y: 2),
          const MapPoint(x: 2.9, y: 2),
        ),
        isNull,
      );
    });

    test('a point outside the bounds is not a destination', () {
      final grid = gridOf(const []);

      expect(
        pathfinder.find(
          grid,
          const MapPoint(x: 1, y: 2),
          const MapPoint(x: 9, y: 2),
        ),
        isNull,
      );
    });

    test('a start outside the bounds has no path', () {
      final grid = gridOf(const []);

      expect(
        pathfinder.find(
          grid,
          const MapPoint(x: -1, y: 2),
          const MapPoint(x: 2, y: 2),
        ),
        isNull,
      );
    });
  });

  group('starting next to a zone', () {
    test('an object that has just stopped at a wall can set off', () {
      final wall = rectangle(3, 0.5, 4, 3.5);
      final grid = gridOf(
        [wall],
        bounds: const MapBounds(x0: 0, y0: 0, x1: 8, y1: 5),
      );
      // The resolver leaves it a gap of 1e-6 from the wall.
      const from = MapPoint(x: 3 - 0.25 - 1e-6, y: 2);
      const to = MapPoint(x: 6, y: 2);

      final path = pathfinder.find(grid, from, to);

      expect(path, isNotNull);
      expectClear(grid, from, path!);
    });
  });

  group('with many obstacles', () {
    final shapes = [
      rectangle(2, 1, 3, 5),
      rectangle(4.5, 3, 5.5, 8),
      rectangle(7, 0, 8, 4),
      const CollisionShape(
        points: [
          MapPoint(x: 9, y: 4),
          MapPoint(x: 11, y: 3),
          MapPoint(x: 10.5, y: 7),
        ],
      ),
      rectangle(0, 6, 3.5, 6.5),
    ];
    final grid = gridOf(
      shapes,
      bounds: const MapBounds(x0: 0, y0: 0, x1: 12, y1: 9),
    );

    test('never goes through a zone, from wherever to wherever', () {
      final random = math.Random(8);
      var found = 0;
      var none = 0;
      for (var i = 0; i < 300; i++) {
        final from = MapPoint(
          x: 0.25 + random.nextDouble() * 11.5,
          y: 0.25 + random.nextDouble() * 8.5,
        );
        final to = MapPoint(
          x: 0.25 + random.nextDouble() * 11.5,
          y: 0.25 + random.nextDouble() * 8.5,
        );
        if (!grid.isPointFree(from) || !grid.isPointFree(to)) continue;

        final path = pathfinder.find(grid, from, to);

        if (path == null) {
          none++;
          continue;
        }
        found++;
        expectClear(grid, from, path);
        expect(path.last, path.isEmpty ? from : to);
        for (final point in path) {
          expect(grid.isPointFree(point), isTrue, reason: '$point');
        }
        // Never more than a detour: the way is not longer than 3 times the
        // straight line plus a few tiles.
        expect(lengthOf(from, path), lessThan(distance(from, to) * 3 + 6));
      }

      expect(found, greaterThan(30));
      expect(found + none, greaterThan(40));
    });

    test(
      'finds the way from a point to another and back, of a similar size',
      () {
        const a = MapPoint(x: 1, y: 1);
        const b = MapPoint(x: 11, y: 8);

        final there = pathfinder.find(grid, a, b)!;
        final back = pathfinder.find(grid, b, a)!;

        expect(
          lengthOf(a, there),
          closeTo(lengthOf(b, back), lengthOf(a, there) * 0.05),
        );
      },
    );
  });

  group('a long way', () {
    // The walkable zone of the big map: 5952 × 928 px on the screen, so about
    // 61 × 61 tiles of box and 15,000 cells.
    test(
      'is found in less than 50 ms on a grid of the size of the big map',
      () {
        const rules = MapRules(
          tileWidth: 128,
          tileHeight: 64,
          renderScale: 2,
          testObjectBaseTiles: 0.5,
          cameraMarginTiles: 2,
          cameraMarginVerticalTiles: 2,
        );
        final zone = WalkableArea.fromScreenRect(
          const ScreenRect(left: 128, top: 128, right: 6080, bottom: 1056),
          IsometricProjection.forStaggered(rules: rules),
        );
        // A few obstacles inside the zone, in tiles.
        final obstacles = [
          for (var i = 0; i < 10; i++)
            rectangle(
              10 + i * 4.0,
              -30 + (i % 3) * 8.0,
              11.5 + i * 4.0,
              -26 + (i % 3) * 8.0,
            ),
        ];
        final grid = NavigationGrid(
          bounds: zone.bounds,
          cellSize: 0.5,
          radius: radius,
          shapes: [...obstacles, ...zone.blockedTriangles],
        );
        expect(grid.columns * grid.rows, greaterThan(14000));

        // From near the left corner of the zone to near its right corner.
        final from = zone.a.copyWith(x: zone.a.x + 1, y: zone.a.y + 0.5);
        final to = MapPoint(x: zone.c.x - 1.2, y: zone.c.y + 0.6);
        expect(grid.isPointFree(from), isTrue);
        expect(grid.isPointFree(to), isTrue);

        // One run to warm up, then the best of several.
        expect(pathfinder.find(grid, from, to), isNotNull);
        var best = const Duration(days: 1);
        for (var i = 0; i < 5; i++) {
          final watch = Stopwatch()..start();
          final path = pathfinder.find(grid, from, to);
          watch.stop();
          expect(path, isNotNull);
          if (watch.elapsed < best) best = watch.elapsed;
        }

        expect(best, lessThan(const Duration(milliseconds: 50)));
      },
    );
  });
}
