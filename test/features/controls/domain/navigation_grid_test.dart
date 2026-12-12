import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';

void main() {
  const radius = 0.25;
  const resolver = CollisionResolver();

  CollisionShape rectangle(double x1, double y1, double x2, double y2) =>
      CollisionShape(
        points: [
          MapPoint(x: x1, y: y1),
          MapPoint(x: x2, y: y1),
          MapPoint(x: x2, y: y2),
          MapPoint(x: x1, y: y2),
        ],
      );

  NavigationGrid gridOf({
    MapBounds bounds = const MapBounds(x0: 0, y0: 0, x1: 4, y1: 4),
    List<CollisionShape> shapes = const [],
    double cell = 0.5,
  }) => NavigationGrid(
    bounds: bounds,
    cellSize: cell,
    radius: radius,
    shapes: shapes,
  );

  group('the cells', () {
    test('cover the bounds, one for each cell size', () {
      final grid = gridOf(
        bounds: const MapBounds(x0: 0, y0: 0, x1: 10, y1: 6),
      );

      expect(grid.columns, 20);
      expect(grid.rows, 12);
    });

    test('a size that does not divide the bounds gets one more cell', () {
      final grid = gridOf(
        bounds: const MapBounds(x0: 0, y0: 0, x1: 10.2, y1: 6),
      );

      expect(grid.columns, 21);
      expect(grid.rows, 12);
    });

    test('start at the corner of the bounds, whatever it is', () {
      final grid = gridOf(
        bounds: const MapBounds(x0: -5, y0: -3, x1: 5, y1: 3),
      );

      expect(grid.centerOf(0, 0), const MapPoint(x: -4.75, y: -2.75));
      expect(grid.centerOf(19, 11), const MapPoint(x: 4.75, y: 2.75));
    });

    test('have the cell that holds a point', () {
      final grid = gridOf();

      expect(grid.cellOf(const MapPoint(x: 0.1, y: 0.1)), (0, 0));
      expect(grid.cellOf(const MapPoint(x: 0.5, y: 0.99)), (1, 1));
      expect(grid.cellOf(const MapPoint(x: 3.9, y: 2.2)), (7, 4));
    });

    test('hold the points on the far sides in the last cell', () {
      final grid = gridOf();

      expect(grid.cellOf(const MapPoint(x: 4, y: 4)), (7, 7));
    });

    test('are not there for a point outside the bounds', () {
      final grid = gridOf();

      expect(grid.cellOf(const MapPoint(x: -0.01, y: 1)), isNull);
      expect(grid.cellOf(const MapPoint(x: 1, y: 4.01)), isNull);
    });

    test('have their own centre as the one of the point of the cell', () {
      final grid = gridOf();

      final centre = grid.centerOf(3, 5);

      expect(grid.cellOf(centre), (3, 5));
    });
  });

  group('a free cell', () {
    test('is every cell of bounds with no zones where a circle fits', () {
      final grid = gridOf();

      for (var c = 0; c < grid.columns; c++) {
        for (var r = 0; r < grid.rows; r++) {
          expect(grid.isFree(c, r), isTrue, reason: '$c $r');
        }
      }
    });

    test('is not there outside the grid', () {
      final grid = gridOf();

      expect(grid.isFree(-1, 0), isFalse);
      expect(grid.isFree(0, -1), isFalse);
      expect(grid.isFree(8, 0), isFalse);
      expect(grid.isFree(0, 8), isFalse);
    });

    test('is not there when the circle would stick out of the bounds', () {
      // A cell of 1 dp has its centre 0.5 from the side: it fits; one of 0.4
      // has it at 0.2, and a circle of 0.25 does not.
      final grid = gridOf(cell: 0.4);

      expect(grid.isFree(0, 0), isFalse);
      expect(grid.isFree(1, 1), isTrue);
    });

    test('is not there where the centre is inside a zone', () {
      final grid = gridOf(shapes: [rectangle(1.5, 1.5, 2.5, 2.5)]);

      expect(grid.isFree(4, 4), isFalse);
      expect(grid.isFree(3, 3), isFalse);
    });

    test(
      'is there where the circle only touches a zone, as for the resolver',
      () {
        // The centre (1.25, 1.75) is exactly 0.25 from the zone: touching is
        // not overlapping. Otherwise a gap of exactly one tile, whose free
        // centres are on its two edges, could not be crossed.
        final grid = gridOf(shapes: [rectangle(1.5, 1.5, 2.5, 2.5)]);

        expect(grid.isFree(2, 3), isTrue);
      },
    );

    test('is not there where the circle overlaps a zone by a little', () {
      // The centre (1.25, 1.75) is 0.24 from a wall that starts at 1.49.
      final grid = gridOf(shapes: [rectangle(1.49, 1.5, 2.5, 2.5)]);

      expect(grid.isFree(2, 3), isFalse);
    });

    test('is there where the circle is clear of the zone', () {
      final grid = gridOf(shapes: [rectangle(1.5, 1.5, 2.5, 2.5)]);

      // (0.75, 2.0) is 0.75 from the zone.
      expect(grid.isFree(1, 3), isTrue);
      expect(grid.isFree(7, 7), isTrue);
    });

    test('is the same as asking the resolver for the centre', () {
      final shapes = [
        rectangle(1, 1, 1.6, 3),
        const CollisionShape(
          points: [
            MapPoint(x: 2.5, y: 0.5),
            MapPoint(x: 3.5, y: 1),
            MapPoint(x: 2.8, y: 2.5),
          ],
        ),
      ];
      final grid = gridOf(shapes: shapes, cell: 0.25);

      for (var c = 1; c < grid.columns - 1; c++) {
        for (var r = 1; r < grid.rows - 1; r++) {
          final centre = grid.centerOf(c, r);
          final overlaps = resolver.overlaps(centre, radius, shapes);
          // A circle that only touches is already blocked: so a free cell is
          // never one that the resolver would call overlapping.
          if (grid.isFree(c, r)) {
            expect(overlaps, isFalse, reason: '$c $r');
          }
          if (overlaps) {
            expect(grid.isFree(c, r), isFalse, reason: '$c $r');
          }
        }
      }
    });

    test(
      'is not there in a shape of fewer than 3 points, which blocks nothing',
      () {
        final grid = gridOf(
          shapes: const [
            CollisionShape(
              points: [MapPoint(x: 2, y: 2), MapPoint(x: 3, y: 3)],
            ),
          ],
        );

        expect(grid.isFree(4, 4), isTrue);
      },
    );

    test('follows the bounds that are not at 0', () {
      final grid = gridOf(
        bounds: const MapBounds(x0: -2, y0: -2, x1: 2, y1: 2),
        shapes: [rectangle(-0.5, -0.5, 0.5, 0.5)],
      );

      // The centre (0.25, 0.25) is inside the zone.
      expect(
        grid.isFree(
          grid.cellOf(const MapPoint(x: 0.25, y: 0.25))!.$1,
          grid.cellOf(const MapPoint(x: 0.25, y: 0.25))!.$2,
        ),
        isFalse,
      );
      expect(grid.isFree(0, 0), isTrue);
    });
  });

  group('a point and a segment', () {
    test('a point is free when a circle fits there', () {
      final grid = gridOf(shapes: [rectangle(1.5, 1.5, 2.5, 2.5)]);

      expect(grid.isPointFree(const MapPoint(x: 0.5, y: 0.5)), isTrue);
      expect(grid.isPointFree(const MapPoint(x: 2, y: 2)), isFalse);
      expect(grid.isPointFree(const MapPoint(x: 1.3, y: 2)), isFalse);
      expect(grid.isPointFree(const MapPoint(x: 1.2, y: 2)), isTrue);
    });

    test('a point at the radius of a zone is free: that is where it stops', () {
      final grid = gridOf(shapes: [rectangle(1.5, 1.5, 2.5, 2.5)]);

      // The resolver leaves a gap of 1e-6 where it stops an object.
      expect(grid.isPointFree(const MapPoint(x: 1.25 - 1e-6, y: 2)), isTrue);
    });

    test('a point outside the bounds or too near their side is not free', () {
      final grid = gridOf();

      expect(grid.isPointFree(const MapPoint(x: -1, y: 1)), isFalse);
      expect(grid.isPointFree(const MapPoint(x: 0.1, y: 1)), isFalse);
      expect(grid.isPointFree(const MapPoint(x: 0.25, y: 1)), isTrue);
      expect(grid.isPointFree(const MapPoint(x: 3.75, y: 3.75)), isTrue);
    });

    test(
      'a segment is free when the circle goes along it without touching',
      () {
        final grid = gridOf(shapes: [rectangle(1.5, 1.5, 2.5, 2.5)]);

        expect(
          grid.segmentIsFree(
            const MapPoint(x: 0.5, y: 0.5),
            const MapPoint(x: 3.5, y: 0.5),
          ),
          isTrue,
        );
      },
    );

    test('a segment through a zone is not free', () {
      final grid = gridOf(shapes: [rectangle(1.5, 1.5, 2.5, 2.5)]);

      expect(
        grid.segmentIsFree(
          const MapPoint(x: 0.5, y: 2),
          const MapPoint(x: 3.5, y: 2),
        ),
        isFalse,
      );
    });

    test('a segment cannot jump over a zone thinner than the circle', () {
      final grid = gridOf(
        bounds: const MapBounds(x0: 0, y0: 0, x1: 10, y1: 4),
        shapes: [rectangle(5, 0, 5.02, 4)],
      );

      expect(
        grid.segmentIsFree(
          const MapPoint(x: 1, y: 2),
          const MapPoint(x: 9, y: 2),
        ),
        isFalse,
      );
    });

    test('a segment that leaves the bounds is not free', () {
      final grid = gridOf();

      expect(
        grid.segmentIsFree(
          const MapPoint(x: 1, y: 1),
          const MapPoint(x: 5, y: 1),
        ),
        isFalse,
      );
    });

    test('a segment of no length is the point', () {
      final grid = gridOf();

      expect(
        grid.segmentIsFree(
          const MapPoint(x: 1, y: 1),
          const MapPoint(x: 1, y: 1),
        ),
        isTrue,
      );
    });

    test(
      'the start of a segment is not judged: the object is already there',
      () {
        final grid = gridOf(shapes: [rectangle(1.5, 1.5, 2.5, 2.5)]);

        // The start is 0.24 from the zone: the circle overlaps it a little, and
        // it can still walk away.
        expect(
          grid.segmentIsFree(
            const MapPoint(x: 1.26, y: 2),
            const MapPoint(x: 0.5, y: 0.5),
          ),
          isTrue,
        );
      },
    );
  });

  group('the nearest free point', () {
    test('of a free point is the point itself', () {
      final grid = gridOf(shapes: [rectangle(1.5, 1.5, 2.5, 2.5)]);

      expect(
        grid.nearestFreePoint(const MapPoint(x: 3.1, y: 0.9)),
        const MapPoint(x: 3.1, y: 0.9),
      );
    });

    test('of a point inside a zone is the nearest place beside it', () {
      final grid = gridOf(shapes: [rectangle(1.5, 1.5, 2.5, 2.5)]);

      final point = grid.nearestFreePoint(const MapPoint(x: 1.6, y: 2));

      // The left face is at 1.5: the circle stops at 1.25.
      expect(point!.x, closeTo(1.25, 1e-4));
      expect(point.y, closeTo(2, 1e-4));
      expect(grid.isPointFree(point), isTrue);
    });

    test('of a point outside the bounds is the nearest one inside', () {
      final grid = gridOf();

      final point = grid.nearestFreePoint(const MapPoint(x: 6, y: -3));

      expect(point, const MapPoint(x: 3.75, y: 0.25));
    });

    test('of a point outside the bounds, with a zone there, is free too', () {
      final grid = gridOf(shapes: [rectangle(3, 0, 4, 0.6)]);

      final point = grid.nearestFreePoint(const MapPoint(x: 3.5, y: -2));

      expect(grid.isPointFree(point!), isTrue);
    });

    test('is null when no place is free at all', () {
      final grid = gridOf(shapes: [rectangle(-1, -1, 5, 5)]);

      expect(grid.nearestFreePoint(const MapPoint(x: 2, y: 2)), isNull);
    });

    test('is always a free point', () {
      final grid = gridOf(
        bounds: const MapBounds(x0: 0, y0: 0, x1: 10, y1: 8),
        shapes: [rectangle(2, 2, 4, 6), rectangle(6, 1, 7, 7)],
      );

      for (var x = -2.0; x < 12; x += 0.7) {
        for (var y = -2.0; y < 10; y += 0.9) {
          final point = grid.nearestFreePoint(MapPoint(x: x, y: y));

          expect(point, isNotNull, reason: '$x $y');
          expect(grid.isPointFree(point!), isTrue, reason: '$x $y');
        }
      }
    });
  });

  group('for a map', () {
    test('uses its limits, its blocked zones and the radius of its object', () {
      const rules = MapRules(
        tileWidth: 128,
        tileHeight: 64,
        renderScale: 2,
        testObjectBaseTiles: 0.5,
        cameraMarginTiles: 2,
        cameraMarginVerticalTiles: 2,
      );
      final map = WorldMap(
        fileName: 'a.tmx',
        widthInTiles: 6,
        heightInTiles: 4,
        rules: rules,
        objects: const [],
        collisions: [rectangle(2, 1, 3, 3)],
      );
      const controls = ControlsRules(
        joystickBaseDp: 112,
        joystickThumbDp: 48,
        joystickRestOpacity: 0.4,
        restZoneDp: 128,
        holdMilliseconds: 200,
        tapSlopDp: 8,
        runTiltThreshold: 0.5,
        walkTilesPerSecond: 1.6,
        runTilesPerSecond: 3.5,
        walkTiredTilesPerSecond: 0.96,
        pathCellTiles: 0.5,
        stuckSeconds: 0.5,
        dogMinTiles: 2,
        dogMaxTiles: 3,
        dogTilesPerSecond: 4,
        dogRepathSeconds: 0.5,
      );

      final grid = NavigationGrid.forMap(map, controls);

      expect(grid.columns, 12);
      expect(grid.rows, 8);
      expect(grid.cellOf(const MapPoint(x: 2.5, y: 2)), isNotNull);
      final (c, r) = grid.cellOf(const MapPoint(x: 2.5, y: 2))!;
      expect(grid.isFree(c, r), isFalse);
      expect(grid.isPointFree(const MapPoint(x: 0.5, y: 0.5)), isTrue);
    });
  });
}
