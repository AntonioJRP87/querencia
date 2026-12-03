import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';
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

  test('polygonContains is what decides the centre inside', () {
    expect(polygonContains(wall.points, const MapPoint(x: 5, y: 5)), isTrue);
  });
}
