import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/entities/walkable_area.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/features/map/domain/services/polygon_geometry.dart';

void main() {
  const resolver = CollisionResolver();
  const radius = 0.25;

  CollisionShape rectangle(double x1, double y1, double x2, double y2) =>
      CollisionShape(
        points: [
          MapPoint(x: x1, y: y1),
          MapPoint(x: x2, y: y1),
          MapPoint(x: x2, y: y2),
          MapPoint(x: x1, y: y2),
        ],
      );

  final wall = rectangle(4, 4, 6, 6);

  /// An L: an arm along x (y from 0 to 1) and an arm along y (x from 0 to 1).
  const ell = CollisionShape(
    points: [
      MapPoint.zero,
      MapPoint(x: 4, y: 0),
      MapPoint(x: 4, y: 1),
      MapPoint(x: 1, y: 1),
      MapPoint(x: 1, y: 4),
      MapPoint(x: 0, y: 4),
    ],
  );

  Matcher at(double x, double y, {double tolerance = 1e-4}) =>
      predicate<MapPoint?>(
        (p) =>
            p != null &&
            (p.x - x).abs() < tolerance &&
            (p.y - y).abs() < tolerance,
        'is near ($x, $y)',
      );

  bool free(MapPoint p, List<CollisionShape> shapes) =>
      !resolver.overlaps(p, radius, shapes);

  group('overlaps', () {
    test('a circle far from the shape does not', () {
      expect(
        resolver.overlaps(const MapPoint(x: 1, y: 1), radius, [wall]),
        isFalse,
      );
    });

    test('a circle that touches the shape with its edge does not', () {
      expect(
        resolver.overlaps(const MapPoint(x: 3.75, y: 5), radius, [wall]),
        isFalse,
      );
    });

    test('a circle that goes into the shape does', () {
      expect(
        resolver.overlaps(const MapPoint(x: 3.8, y: 5), radius, [wall]),
        isTrue,
      );
    });

    test('a circle whose centre is inside the shape does', () {
      expect(
        resolver.overlaps(const MapPoint(x: 5, y: 5), radius, [wall]),
        isTrue,
      );
    });

    test('with no shapes nothing overlaps', () {
      expect(
        resolver.overlaps(const MapPoint(x: 5, y: 5), radius, const []),
        isFalse,
      );
    });

    test('a shape with fewer than three points blocks nothing', () {
      const degenerate = CollisionShape(
        points: [MapPoint.zero, MapPoint(x: 1, y: 1)],
      );

      expect(
        resolver.overlaps(const MapPoint(x: 0.5, y: 0.5), radius, [degenerate]),
        isFalse,
      );
    });
  });

  group('pushOut: nothing to push', () {
    test('a circle that is free stays where it is', () {
      const centre = MapPoint(x: 1, y: 1);

      expect(resolver.pushOut(centre, radius, [wall]), centre);
    });

    test('with no shapes it stays where it is', () {
      const centre = MapPoint(x: 5, y: 5);

      expect(resolver.pushOut(centre, radius, const []), centre);
    });
  });

  group('pushOut: a rectangle', () {
    test('a circle that goes into a side comes out through that side', () {
      final result = resolver.pushOut(const MapPoint(x: 3.9, y: 5), radius, [
        wall,
      ]);

      expect(result, at(3.75, 5));
    });

    test('through the shortest side, not the first one', () {
      // Close to the left side (0.1) and far from the top one (1.5).
      final result = resolver.pushOut(const MapPoint(x: 4.1, y: 5.5), radius, [
        wall,
      ]);

      expect(result, at(3.75, 5.5));
    });

    test('a circle at a corner is pushed along the diagonal', () {
      final result = resolver.pushOut(const MapPoint(x: 3.9, y: 3.9), radius, [
        wall,
      ]);

      // The corner (4, 4) and a distance of the radius along the diagonal.
      expect(
        result,
        at(4 - 0.25 / 1.4142135623730951, 4 - 0.25 / 1.4142135623730951),
      );
    });

    test('a centre inside the shape comes out through the nearest side', () {
      expect(
        resolver.pushOut(const MapPoint(x: 4.3, y: 5), radius, [wall]),
        at(3.75, 5),
      );
      expect(
        resolver.pushOut(const MapPoint(x: 5.9, y: 5), radius, [wall]),
        at(6.25, 5),
      );
      expect(
        resolver.pushOut(const MapPoint(x: 5, y: 4.2), radius, [wall]),
        at(5, 3.75),
      );
      expect(
        resolver.pushOut(const MapPoint(x: 5, y: 5.8), radius, [wall]),
        at(5, 6.25),
      );
    });

    test('the result never overlaps the shape', () {
      final result = resolver.pushOut(const MapPoint(x: 3.9, y: 5), radius, [
        wall,
      ]);

      expect(free(result!, [wall]), isTrue);
    });
  });

  group('pushOut: a polygon that is not a rectangle', () {
    test('a triangle pushes along the normal of its slanted side', () {
      const triangle = CollisionShape(
        points: [
          MapPoint.zero,
          MapPoint(x: 4, y: 0),
          MapPoint(x: 0, y: 4),
        ],
      );

      // Beside the slanted side x + y = 4, towards the outside.
      final result = resolver.pushOut(const MapPoint(x: 2.1, y: 2.1), radius, [
        triangle,
      ]);

      expect(result, isNotNull);
      expect(free(result!, [triangle]), isTrue);
      expect(result.x, closeTo(result.y, 1e-6));
      expect(result.x + result.y, greaterThan(4));
    });
  });

  group('pushOut: a polygon with a notch (concave)', () {
    test('a circle in the notch, away from the sides, is free', () {
      const centre = MapPoint(x: 1.5, y: 1.5);

      expect(resolver.pushOut(centre, radius, [ell]), centre);
    });

    test('a circle at the inner corner is pushed into the notch', () {
      final result = resolver.pushOut(const MapPoint(x: 1.1, y: 1.1), radius, [
        ell,
      ]);

      expect(result, isNotNull);
      expect(free(result!, [ell]), isTrue);
      expect(result.x, greaterThan(1));
      expect(result.y, greaterThan(1));
    });

    test('a circle inside an arm comes out through the nearest side', () {
      expect(
        resolver.pushOut(const MapPoint(x: 2, y: 0.3), radius, [ell]),
        at(2, -0.25),
      );
      expect(
        resolver.pushOut(const MapPoint(x: 0.3, y: 2), radius, [ell]),
        at(-0.25, 2),
      );
    });

    test('a circle inside an arm, nearest to the notch, comes out into it', () {
      final result = resolver.pushOut(const MapPoint(x: 2.5, y: 0.8), radius, [
        ell,
      ]);

      expect(result, at(2.5, 1.25));
    });
  });

  group('pushOut: shapes that overlap are one', () {
    final left = rectangle(0, 0, 2, 2);
    final right = rectangle(1.5, 0, 3.5, 2);

    test('a circle at the left side of the union comes out through it', () {
      final result = resolver.pushOut(const MapPoint(x: 0.1, y: 1), radius, [
        left,
        right,
      ]);

      expect(result, at(-0.25, 1));
    });

    test(
      'a circle at the seam, between the two, is not trapped by one of them',
      () {
        // Inside both: pushing out of one lands inside the other.
        final result = resolver.pushOut(
          const MapPoint(x: 1.75, y: 0.5),
          radius,
          [left, right],
        );

        expect(result, isNotNull);
        expect(free(result!, [left, right]), isTrue);
      },
    );

    test('the order of the shapes does not matter', () {
      const centre = MapPoint(x: 1.75, y: 1);

      final one = resolver.pushOut(centre, radius, [left, right]);
      final other = resolver.pushOut(centre, radius, [right, left]);

      expect(one, isNotNull);
      expect(other, one);
    });

    test('a circle on the top of the union slides out through the top', () {
      final result = resolver.pushOut(const MapPoint(x: 1.75, y: 1.9), radius, [
        left,
        right,
      ]);

      expect(result, at(1.75, 2.25));
    });
  });

  group('pushOut: a shape smaller than the circle', () {
    test('still blocks it', () {
      final tiny = rectangle(5, 5, 5.1, 5.1);

      final result = resolver.pushOut(
        const MapPoint(x: 5.05, y: 5.05),
        radius,
        [tiny],
      );

      expect(result, isNotNull);
      expect(free(result!, [tiny]), isTrue);
    });
  });

  group('pushOut: no way out', () {
    test('a gap narrower than the circle gives no result', () {
      // Two walls 0.3 apart: the circle, 0.5 wide, does not fit between them.
      final a = rectangle(0, 0, 2, 2);
      final b = rectangle(2.3, 0, 4, 2);

      expect(
        resolver.pushOut(const MapPoint(x: 2.15, y: 1), radius, [a, b]),
        isNull,
      );
    });

    test('a circle that is walled in gives null', () {
      // A ring of four walls around a hole 0.3 wide.
      final ring = [
        rectangle(0, 0, 5, 2),
        rectangle(0, 2.3, 5, 5),
        rectangle(0, 2, 2, 2.3),
        rectangle(2.3, 2, 5, 2.3),
      ];

      expect(
        resolver.pushOut(const MapPoint(x: 2.15, y: 2.15), radius, ring),
        isNull,
      );
    });

    test('a gap that is wide enough lets it through', () {
      final a = rectangle(0, 0, 2, 2);
      final b = rectangle(3, 0, 5, 2);

      const centre = MapPoint(x: 2.5, y: 1);

      expect(resolver.pushOut(centre, radius, [a, b]), centre);
    });
  });

  group('pushOut: whatever the position, the result is free or null', () {
    test('over a grid of positions around two shapes', () {
      final shapes = [ell, rectangle(2, 2, 3.5, 3.5), rectangle(3, 3, 5, 4)];
      var pushed = 0;

      for (var i = 0; i <= 41; i++) {
        for (var j = 0; j <= 41; j++) {
          final x = -1 + i * 0.17;
          final y = -1 + j * 0.17;
          final centre = MapPoint(x: x, y: y);
          final result = resolver.pushOut(centre, radius, shapes);
          if (result != null) {
            expect(free(result, shapes), isTrue, reason: '$centre -> $result');
            if (result != centre) pushed++;
          }
        }
      }

      expect(pushed, greaterThan(50));
    });

    test('and a free circle is never moved', () {
      final shapes = [ell, rectangle(2, 2, 3.5, 3.5)];

      for (var i = 0; i <= 22; i++) {
        for (var j = 0; j <= 22; j++) {
          final x = -1 + i * 0.31;
          final y = -1 + j * 0.31;
          final centre = MapPoint(x: x, y: y);
          if (free(centre, shapes)) {
            expect(resolver.pushOut(centre, radius, shapes), centre);
          }
        }
      }
    });
  });

  group('move', () {
    const width = 12.0;
    const height = 12.0;

    MapPoint move(
      MapPoint from,
      MapPoint to,
      List<CollisionShape> shapes, {
      double r = radius,
    }) => resolver.move(
      from: from,
      to: to,
      radius: r,
      shapes: shapes,
      bounds: const MapBounds(x0: 0, y0: 0, x1: width, y1: height),
    );

    test('with nothing in the way it arrives', () {
      expect(
        move(const MapPoint(x: 1, y: 1), const MapPoint(x: 8, y: 6), const []),
        at(8, 6),
      );
    });

    test('moving to where it already is changes nothing', () {
      const here = MapPoint(x: 3, y: 3);

      expect(move(here, here, [wall]), here);
    });

    test('a wall in the way stops it at the edge', () {
      final result = move(
        const MapPoint(x: 2, y: 5),
        const MapPoint(x: 5, y: 5),
        [wall],
      );

      expect(result, at(3.75, 5));
    });

    test('aiming into the wall, it ends at the nearest edge of the path', () {
      final result = move(
        const MapPoint(x: 2, y: 5),
        const MapPoint(x: 5.5, y: 5),
        [wall],
      );

      expect(result, at(3.75, 5));
    });

    test('a diagonal against a wall slides along it up to the target', () {
      final tall = rectangle(4, 0, 4.5, 8);

      final result = move(
        const MapPoint(x: 3, y: 2),
        const MapPoint(x: 5, y: 4),
        [tall],
      );

      expect(result, at(3.75, 4));
    });

    test('a wall that is not in the way does not matter', () {
      expect(
        move(const MapPoint(x: 1, y: 1), const MapPoint(x: 3, y: 1), [wall]),
        at(3, 1),
      );
    });

    test('rubbing a wall and going past its corner does not snag', () {
      // At y = 3.8 the circle is 0.2 from the bottom of the wall: it slides.
      final result = move(
        const MapPoint(x: 3.5, y: 3.8),
        const MapPoint(x: 7, y: 3.8),
        [wall],
      );

      expect(result, at(7, 3.8));
    });

    test('going round a corner: the path continues on the free side', () {
      final result = move(
        const MapPoint(x: 3, y: 3.9),
        const MapPoint(x: 7, y: 7),
        [wall],
      );

      expect(result, isNotNull);
      expect(free(result, [wall]), isTrue);
      expect(result.x, greaterThan(3.7));
    });

    test('a very long jump over a thin wall does not go through it', () {
      final thin = rectangle(5, 0, 5.1, 10);

      final result = move(
        const MapPoint(x: 1, y: 5),
        const MapPoint(x: 9, y: 5),
        [thin],
      );

      expect(result.x, lessThan(5));
      expect(result, at(4.75, 5));
    });

    test('a very long jump over a very thin wall, aimed slantwise', () {
      final thin = rectangle(5, 0, 5.02, 12);

      final result = move(
        const MapPoint(x: 1, y: 2),
        const MapPoint(x: 11, y: 10),
        [thin],
      );

      expect(result.x, lessThan(5));
      expect(free(result, [thin]), isTrue);
    });

    test('a target inside a wall ends at the border of the wall', () {
      final result = move(
        const MapPoint(x: 1, y: 5),
        const MapPoint(x: 5, y: 5),
        [wall],
      );

      expect(result, at(3.75, 5));
    });

    test('rubbing the inner corner of an L slides along its arm', () {
      // Along the top of the arm that runs along x (y = 1), pressing down.
      final result = move(
        const MapPoint(x: 1.5, y: 1.5),
        const MapPoint(x: 3.5, y: 0.9),
        [ell],
      );

      expect(free(result, [ell]), isTrue);
      expect(result.x, closeTo(3.5, 1e-3));
      expect(result.y, closeTo(1.25, 1e-3));
    });

    test('no way out: it does not move', () {
      final ring = [
        rectangle(0, 0, 5, 2),
        rectangle(0, 2.3, 5, 5),
        rectangle(0, 2, 2, 2.3),
        rectangle(2.3, 2, 5, 2.3),
      ];
      const stuck = MapPoint(x: 2.15, y: 2.15);

      expect(move(stuck, const MapPoint(x: 4, y: 4), ring), stuck);
    });
  });

  group('move: the limits of the map', () {
    MapPoint move(
      MapPoint from,
      MapPoint to, {
      List<CollisionShape> shapes = const [],
    }) => resolver.move(
      from: from,
      to: to,
      radius: radius,
      shapes: shapes,
      bounds: const MapBounds(x0: 0, y0: 0, x1: 12, y1: 8),
    );

    test('a target beyond the right side ends at the edge', () {
      expect(
        move(const MapPoint(x: 10, y: 4), const MapPoint(x: 20, y: 4)),
        at(11.75, 4),
      );
    });

    test('a target beyond the corner of the origin ends at the corner', () {
      expect(
        move(const MapPoint(x: 1, y: 1), const MapPoint(x: -5, y: -5)),
        at(0.25, 0.25),
      );
    });

    test('a target far below slides along the bottom side', () {
      expect(
        move(const MapPoint(x: 2, y: 7), const MapPoint(x: 9, y: 30)),
        at(9, 7.75),
      );
    });

    test('the map is as big as it says, not as big as another', () {
      expect(
        move(const MapPoint(x: 2, y: 2), const MapPoint(x: 2, y: 100)),
        at(2, 7.75),
      );
    });

    test('a map narrower than the circle keeps it in the middle', () {
      final result = resolver.move(
        from: const MapPoint(x: 0.2, y: 3),
        to: const MapPoint(x: 0.2, y: 5),
        radius: radius,
        shapes: const [],
        bounds: const MapBounds(x0: 0, y0: 0, x1: 0.4, y1: 8),
      );

      expect(result, at(0.2, 5));
    });

    test('a zone that crosses the limit of the map leaves no gap', () {
      final crossing = rectangle(5, 6, 5.5, 20);

      final result = move(
        const MapPoint(x: 3, y: 7),
        const MapPoint(x: 9, y: 7),
        shapes: [crossing],
      );

      expect(result.x, lessThan(5));
    });
  });

  group('move: whatever the path, the result is free and inside', () {
    test('over many starts and targets around three shapes', () {
      final shapes = [ell, rectangle(2, 2, 3.5, 3.5), rectangle(3, 3, 5, 4)];
      var moved = 0;

      for (var i = 0; i < 12; i++) {
        for (var j = 0; j < 12; j++) {
          final from = MapPoint(x: 5 + i * 0.4, y: 5 + j * 0.4);
          if (resolver.overlaps(from, radius, shapes)) continue;
          for (var k = 0; k < 6; k++) {
            final to = MapPoint(x: -1 + k * 3.1, y: -1 + (i + j + k) * 0.9);
            final result = resolver.move(
              from: from,
              to: to,
              radius: radius,
              shapes: shapes,
              bounds: const MapBounds(x0: 0, y0: 0, x1: 12, y1: 12),
            );

            expect(
              free(result, shapes),
              isTrue,
              reason: '$from -> $to = $result',
            );
            expect(result.x, inInclusiveRange(radius, 12 - radius));
            expect(result.y, inInclusiveRange(radius, 12 - radius));
            if (result != from) moved++;
          }
        }
      }

      expect(moved, greaterThan(100));
    });
  });

  group('move with limits that do not start at 0', () {
    const bounds = MapBounds(x0: -5, y0: -3, x1: 5, y1: 3);

    MapPoint move(MapPoint from, MapPoint to) => resolver.move(
      from: from,
      to: to,
      radius: radius,
      shapes: const [],
      bounds: bounds,
    );

    test('stops one radius before the far sides', () {
      final result = move(MapPoint.zero, const MapPoint(x: 20, y: 20));

      expect(result.x, closeTo(5 - radius, 1e-9));
      expect(result.y, closeTo(3 - radius, 1e-9));
    });

    test('stops one radius after the near sides, with negative values', () {
      final result = move(MapPoint.zero, const MapPoint(x: -20, y: -20));

      expect(result.x, closeTo(-5 + radius, 1e-9));
      expect(result.y, closeTo(-3 + radius, 1e-9));
    });

    test('moves inside them without any change', () {
      final result = move(
        const MapPoint(x: -2, y: -1),
        const MapPoint(x: 3, y: 2),
      );

      expect(result, const MapPoint(x: 3, y: 2));
    });

    test('a box narrower than the circle keeps it in the middle', () {
      final result = resolver.move(
        from: MapPoint.zero,
        to: const MapPoint(x: 9, y: 0),
        radius: radius,
        shapes: const [],
        bounds: const MapBounds(x0: 2, y0: -3, x1: 2.4, y1: 3),
      );

      expect(result.x, closeTo(2.2, 1e-9));
    });
  });

  group('move inside a walkable zone that is turned', () {
    // A rectangle of 1280 × 640 px on the screen: on the map it is a square
    // turned 45 degrees with its corners at (0, 0), (10, -10), (20, 0) and
    // (10, 10), whose box goes from 0 to 20 in x and from -10 to 10 in y.
    const rules = MapRules(
      tileWidth: 128,
      tileHeight: 64,
      renderScale: 2,
      testObjectBaseTiles: 0.5,
      cameraMarginTiles: 2,
      cameraMarginVerticalTiles: 2,
    );
    final area = WalkableArea.fromScreenRect(
      const ScreenRect(left: 0, top: 0, right: 1280, bottom: 640),
      IsometricProjection.forStaggered(rules: rules),
    );
    final shapes = area.blockedTriangles;

    MapPoint move(MapPoint from, MapPoint to) => resolver.move(
      from: from,
      to: to,
      radius: radius,
      shapes: shapes,
      bounds: area.bounds,
    );

    test('the zone itself is free and its box is not', () {
      expect(
        resolver.overlaps(const MapPoint(x: 10, y: 0), radius, shapes),
        isFalse,
      );
      expect(
        resolver.overlaps(const MapPoint(x: 1, y: -9), radius, shapes),
        isTrue,
      );
    });

    test('stops at the slanting edge that faces it, not at the box', () {
      final result = move(
        const MapPoint(x: 10, y: 0),
        const MapPoint(x: 30, y: 0),
      );

      // The corner (20, 0) is too narrow for the circle: it stops where the
      // two edges are 2 radii apart, a radius times the root of 2 before it.
      expect(result.y, closeTo(0, 1e-6));
      expect(result.x, inInclusiveRange(20 - radius * 1.4143, 19.6465));
    });

    test('slides along the slanting edge towards the target', () {
      final result = move(
        const MapPoint(x: 15, y: -2),
        const MapPoint(x: 19, y: -6),
      );

      // The edge from (10, -10) to (20, 0) is the line y = x - 20. The foot of
      // the target on it is (16.5, -3.5); the circle stays a radius inside.
      final distanceToEdge = (result.y - result.x + 20) / 1.4142135623730951;
      expect(distanceToEdge, closeTo(radius, 1e-3));
      expect(result.x, closeTo(16.5 - radius / 1.4142135623730951, 0.1));
    });

    test('never ends in a triangle, however it is asked to go', () {
      for (var i = 0; i < 12; i++) {
        for (var j = 0; j < 12; j++) {
          final to = MapPoint(x: -2 + i * 2.5, y: -12 + j * 2.1);
          final result = move(const MapPoint(x: 10, y: 0), to);

          expect(
            resolver.overlaps(result, radius, shapes),
            isFalse,
            reason: '$to = $result',
          );
          expect(area.bounds.contains(result), isTrue, reason: '$to');
        }
      }
    });

    test('goes towards a corner of the box and stops at the edge', () {
      final result = move(
        const MapPoint(x: 10, y: 0),
        const MapPoint(x: 0.5, y: -9.5),
      );

      // The edge from (0, 0) to (10, -10) is the line y = -x, and the zone is
      // where x + y is above 0.
      final distanceToEdge = (result.y + result.x).abs() / 1.4142135623730951;
      expect(distanceToEdge, closeTo(radius, 1e-3));
      // And on the side of the zone, not of the triangle.
      expect(result.x + result.y, greaterThan(0));
    });
  });

  test('polygonContains is what decides the centre inside', () {
    expect(polygonContains(wall.points, const MapPoint(x: 5, y: 5)), isTrue);
  });
}
