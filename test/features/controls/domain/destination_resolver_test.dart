import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/services/destination_resolver.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/controls/domain/services/pathfinder.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

void main() {
  const radius = 0.25;
  const resolver = DestinationResolver();
  const pathfinder = Pathfinder();

  CollisionShape rectangle(double x1, double y1, double x2, double y2) =>
      CollisionShape(
        points: [
          MapPoint(x: x1, y: y1),
          MapPoint(x: x2, y: y1),
          MapPoint(x: x2, y: y2),
          MapPoint(x: x1, y: y2),
        ],
      );

  /// A room of 8 × 5 tiles with a wall of 1 × 3 in the middle: the way round
  /// is below it.
  final wall = rectangle(3, 0.5, 4, 3.5);
  const room = MapBounds(x0: 0, y0: 0, x1: 8, y1: 5);

  NavigationGrid gridOf(
    List<CollisionShape> zones, {
    MapBounds bounds = room,
  }) => NavigationGrid(
    bounds: bounds,
    cellSize: 0.5,
    radius: radius,
    shapes: zones,
  );

  double distance(MapPoint a, MapPoint b) =>
      math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

  Matcher near(double x, double y, [double tolerance = 1e-4]) =>
      predicate<MapPoint>(
        (p) => (p.x - x).abs() < tolerance && (p.y - y).abs() < tolerance,
        'is near ($x, $y)',
      );

  group('a point that is free and can be reached', () {
    test('is the destination as it was touched', () {
      final grid = gridOf([wall]);

      final path = resolver.resolve(
        grid: grid,
        zones: [wall],
        from: const MapPoint(x: 1, y: 2),
        tapped: const MapPoint(x: 6.3, y: 1.7),
      )!;

      expect(path.destination, const MapPoint(x: 6.3, y: 1.7));
      expect(path.waypoints.last, const MapPoint(x: 6.3, y: 1.7));
    });

    test('has a way round the wall that ends at the destination', () {
      final grid = gridOf([wall]);

      final path = resolver.resolve(
        grid: grid,
        zones: [wall],
        from: const MapPoint(x: 1, y: 2),
        tapped: const MapPoint(x: 6, y: 2),
      )!;

      expect(path.waypoints.length, greaterThan(1));
      var last = const MapPoint(x: 1, y: 2);
      for (final point in path.waypoints) {
        expect(grid.segmentIsFree(last, point), isTrue);
        last = point;
      }
    });

    test('where the object already is has a way of no steps', () {
      final grid = gridOf([wall]);

      final path = resolver.resolve(
        grid: grid,
        zones: [wall],
        from: const MapPoint(x: 1, y: 2),
        tapped: const MapPoint(x: 1, y: 2),
      )!;

      expect(path.waypoints, isEmpty);
      expect(path.destination, const MapPoint(x: 1, y: 2));
    });
  });

  group('a point inside a zone or too near it', () {
    test(
      'goes to the free point that is nearest, on the side it is nearest',
      () {
        final grid = gridOf([wall]);

        final path = resolver.resolve(
          grid: grid,
          zones: [wall],
          from: const MapPoint(x: 1, y: 2),
          tapped: const MapPoint(x: 3.2, y: 2),
        )!;

        // The left face of the wall is at x = 3: a circle of 0.25 stops at
        // 2.75.
        expect(path.destination, near(2.75, 2));
        expect(grid.isPointFree(path.destination), isTrue);
      },
    );

    test('a point too near the wall for the circle goes beside it', () {
      final grid = gridOf([wall]);

      final path = resolver.resolve(
        grid: grid,
        zones: [wall],
        from: const MapPoint(x: 1, y: 2),
        tapped: const MapPoint(x: 2.9, y: 2),
      )!;

      expect(path.destination, near(2.75, 2));
    });

    test('from the other side it goes to the other face', () {
      final grid = gridOf([wall]);

      final path = resolver.resolve(
        grid: grid,
        zones: [wall],
        from: const MapPoint(x: 6, y: 2),
        tapped: const MapPoint(x: 3.8, y: 2),
      )!;

      expect(path.destination, near(4.25, 2));
    });

    test('with two equal ways takes the one with the lower y, then x', () {
      final grid = gridOf([wall]);

      // The middle of the wall: 0.5 from both faces, from the left.
      final path = resolver.resolve(
        grid: grid,
        zones: [wall],
        from: const MapPoint(x: 1, y: 2),
        tapped: const MapPoint(x: 3.5, y: 2),
      )!;

      expect(path.destination.x, lessThan(3));
    });

    test('is the same every time', () {
      final grid = gridOf([wall]);

      MapPoint destination() => resolver
          .resolve(
            grid: grid,
            zones: [wall],
            from: const MapPoint(x: 1, y: 2),
            tapped: const MapPoint(x: 3.5, y: 2),
          )!
          .destination;

      expect(destination(), destination());
    });
  });

  group('a point on an object', () {
    test(
      'goes beside the object, near its base, not to where it was touched',
      () {
        final grid = gridOf([wall]);

        // The object stands on the bottom edge of the wall, and the touch was
        // on
        // the top of its image, up in the wall.
        final path = resolver.resolve(
          grid: grid,
          zones: [wall],
          from: const MapPoint(x: 1, y: 2),
          tapped: const MapPoint(x: 3.5, y: 1),
          objectBase: const MapPoint(x: 3.5, y: 3.5),
        )!;

        expect(path.destination, near(3.5, 3.75));
        expect(grid.isPointFree(path.destination), isTrue);
      },
    );

    test('does not use the touch even if it was a free point', () {
      final grid = gridOf([wall]);

      final path = resolver.resolve(
        grid: grid,
        zones: [wall],
        from: const MapPoint(x: 1, y: 2),
        tapped: const MapPoint(x: 6, y: 2),
        objectBase: const MapPoint(x: 3.5, y: 3.5),
      )!;

      expect(path.destination, near(3.5, 3.75));
    });

    test('an object that has no zone goes where its base is', () {
      final grid = gridOf([wall]);

      final path = resolver.resolve(
        grid: grid,
        zones: [wall],
        from: const MapPoint(x: 1, y: 2),
        tapped: const MapPoint(x: 6, y: 4),
        objectBase: const MapPoint(x: 6, y: 3),
      )!;

      expect(path.destination, const MapPoint(x: 6, y: 3));
    });

    test('with its door in a dead end, the one that can be reached', () {
      // A U of walls: the object at the bottom of the U, closed by a lid.
      final zones = [
        rectangle(5, 1, 7, 1.2),
        rectangle(5, 2.8, 7, 3),
        rectangle(5, 1, 5.2, 3),
        rectangle(6.8, 1, 7, 3),
      ];
      final grid = gridOf(zones);

      final path = resolver.resolve(
        grid: grid,
        zones: zones,
        from: const MapPoint(x: 1, y: 2),
        tapped: const MapPoint(x: 6, y: 2),
        objectBase: const MapPoint(x: 6, y: 2),
      )!;

      expect(path.waypoints, isNotEmpty);
      expect(grid.isPointFree(path.destination), isTrue);
    });
  });

  group('a point that cannot be reached', () {
    // A closed room of walls inside the room.
    final ring = [
      rectangle(5, 1, 7, 1.2),
      rectangle(5, 2.8, 7, 3),
      rectangle(5, 1, 5.2, 3),
      rectangle(6.8, 1, 7, 3),
    ];

    test('goes to the nearest point that can be reached', () {
      final grid = gridOf(ring);
      const from = MapPoint(x: 1, y: 2);
      const tapped = MapPoint(x: 6, y: 2);

      final path = resolver.resolve(
        grid: grid,
        zones: ring,
        from: from,
        tapped: tapped,
      )!;

      // The destination has a way, and no cell that has one is nearer.
      expect(pathfinder.find(grid, from, path.destination), isNotNull);
      var nearest = double.infinity;
      for (var c = 0; c < grid.columns; c++) {
        for (var r = 0; r < grid.rows; r++) {
          if (!grid.isFree(c, r)) continue;
          final centre = grid.centerOf(c, r);
          if (pathfinder.find(grid, from, centre) == null) continue;
          nearest = math.min(nearest, distance(centre, tapped));
        }
      }
      expect(distance(path.destination, tapped), closeTo(nearest, 1e-9));
    });

    test('the destination is outside the room that is closed', () {
      final grid = gridOf(ring);

      final path = resolver.resolve(
        grid: grid,
        zones: ring,
        from: const MapPoint(x: 1, y: 2),
        tapped: const MapPoint(x: 6, y: 2),
      )!;

      final insideRing =
          path.destination.x > 5.2 &&
          path.destination.x < 6.8 &&
          path.destination.y > 1.2 &&
          path.destination.y < 2.8;
      expect(insideRing, isFalse);
    });

    test('from inside the closed room, a point outside it is not reached, '
        'but the nearest one inside is', () {
      final grid = gridOf(ring);

      final path = resolver.resolve(
        grid: grid,
        zones: ring,
        from: const MapPoint(x: 6, y: 2),
        tapped: const MapPoint(x: 1, y: 2),
      )!;

      // Inside, the nearest cell to the west wall.
      expect(path.destination.x, lessThan(6));
      expect(path.destination.x, greaterThan(5.2));
    });
  });

  group('a point outside the walkable bounds', () {
    test('goes to the nearest point of the bounds that can be reached', () {
      final grid = gridOf([wall]);

      final path = resolver.resolve(
        grid: grid,
        zones: [wall],
        from: const MapPoint(x: 1, y: 2),
        tapped: const MapPoint(x: 8.3, y: 2),
      )!;

      // Two cells are as near, one above and one below: the lower y wins.
      expect(path.destination, near(7.75, 1.75));
    });

    test('a point in a corner of the bounds', () {
      final grid = gridOf(const []);

      final path = resolver.resolve(
        grid: grid,
        zones: const [],
        from: const MapPoint(x: 4, y: 2),
        tapped: const MapPoint(x: -2, y: -2),
      )!;

      expect(path.destination, near(0.25, 0.25));
    });
  });

  group('with no way at all', () {
    test('from a point outside the bounds there is none', () {
      final grid = gridOf([wall]);

      expect(
        resolver.resolve(
          grid: grid,
          zones: [wall],
          from: const MapPoint(x: -3, y: 2),
          tapped: const MapPoint(x: 6, y: 2),
        ),
        isNull,
      );
    });

    test('from a place where nothing around is free there is none', () {
      // Deep inside a big zone: its own cell and its neighbours are blocked.
      final zones = [rectangle(2, 1, 6, 4)];
      final grid = gridOf(zones);

      expect(
        resolver.resolve(
          grid: grid,
          zones: zones,
          from: const MapPoint(x: 4, y: 2.5),
          tapped: const MapPoint(x: 7, y: 4),
        ),
        isNull,
      );
    });
  });

  group('reaching', () {
    test('what the grid says can be reached is what the pathfinder finds', () {
      final zones = [
        wall,
        rectangle(5, 3, 7, 3.2),
        rectangle(5, 3, 5.2, 5),
        rectangle(6.8, 3, 7, 5),
      ];
      final grid = gridOf(zones);
      const from = MapPoint(x: 1, y: 2);
      final start = grid.cellOf(from)!;

      final reached = grid.reachableFrom(start.$1, start.$2);

      var checked = 0;
      for (var c = 0; c < grid.columns; c++) {
        for (var r = 0; r < grid.rows; r++) {
          if (!grid.isFree(c, r)) continue;
          final found = pathfinder.find(grid, from, grid.centerOf(c, r));
          expect(
            reached.contains(grid.indexOf(c, r)),
            found != null,
            reason: '$c $r',
          );
          checked++;
        }
      }
      expect(checked, greaterThan(100));
      expect(reached, isNotEmpty);
    });

    test('a cell that is not free is not reached, unless it is the start', () {
      final grid = gridOf([wall]);

      final reached = grid.reachableFrom(0, 0);

      expect(reached.contains(grid.indexOf(0, 0)), isTrue);
      for (final index in reached) {
        final column = index % grid.columns;
        final row = index ~/ grid.columns;
        expect(
          grid.isFree(column, row) || index == grid.indexOf(0, 0),
          isTrue,
        );
      }
    });
  });
}
