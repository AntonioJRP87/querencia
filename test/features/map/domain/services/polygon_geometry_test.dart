import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/services/polygon_geometry.dart';

void main() {
  const square = [
    MapPoint.zero,
    MapPoint(x: 4, y: 0),
    MapPoint(x: 4, y: 4),
    MapPoint(x: 0, y: 4),
  ];

  /// An L: an arm along x (y from 0 to 1) and an arm along y (x from 0 to 1).
  const ell = [
    MapPoint.zero,
    MapPoint(x: 4, y: 0),
    MapPoint(x: 4, y: 1),
    MapPoint(x: 1, y: 1),
    MapPoint(x: 1, y: 4),
    MapPoint(x: 0, y: 4),
  ];

  Matcher nearPoint(MapPoint p) => predicate<MapPoint>(
    (v) => (v.x - p.x).abs() < 1e-9 && (v.y - p.y).abs() < 1e-9,
    'is near (${p.x}, ${p.y})',
  );

  group('closestPointOnSegment', () {
    const a = MapPoint.zero;
    const b = MapPoint(x: 4, y: 0);

    test('a point beside the middle goes straight to the segment', () {
      expect(
        closestPointOnSegment(a, b, const MapPoint(x: 2, y: 3)),
        nearPoint(const MapPoint(x: 2, y: 0)),
      );
    });

    test('a point beyond an end goes to that end', () {
      expect(
        closestPointOnSegment(a, b, const MapPoint(x: 7, y: 1)),
        nearPoint(b),
      );
      expect(
        closestPointOnSegment(a, b, const MapPoint(x: -3, y: -1)),
        nearPoint(a),
      );
    });

    test('a point on the segment is its own closest point', () {
      expect(
        closestPointOnSegment(a, b, const MapPoint(x: 1, y: 0)),
        nearPoint(const MapPoint(x: 1, y: 0)),
      );
    });

    test('a segment that is a single point gives that point', () {
      expect(
        closestPointOnSegment(a, a, const MapPoint(x: 5, y: 5)),
        nearPoint(a),
      );
    });
  });

  group('polygonContains', () {
    test('a point inside a square', () {
      expect(polygonContains(square, const MapPoint(x: 2, y: 2)), isTrue);
    });

    test('a point outside a square', () {
      expect(polygonContains(square, const MapPoint(x: 5, y: 2)), isFalse);
      expect(polygonContains(square, const MapPoint(x: -0.1, y: 2)), isFalse);
      expect(polygonContains(square, const MapPoint(x: 2, y: 4.1)), isFalse);
    });

    test('in the arms of an L, but not in its notch', () {
      expect(polygonContains(ell, const MapPoint(x: 2, y: 0.5)), isTrue);
      expect(polygonContains(ell, const MapPoint(x: 0.5, y: 2)), isTrue);
      expect(polygonContains(ell, const MapPoint(x: 2, y: 2)), isFalse);
    });

    test('a triangle', () {
      const triangle = [
        MapPoint.zero,
        MapPoint(x: 4, y: 0),
        MapPoint(x: 0, y: 4),
      ];

      expect(polygonContains(triangle, const MapPoint(x: 1, y: 1)), isTrue);
      expect(polygonContains(triangle, const MapPoint(x: 3, y: 3)), isFalse);
    });

    test('with fewer than three points nothing is inside', () {
      expect(
        polygonContains(const [
          MapPoint.zero,
          MapPoint(x: 4, y: 0),
        ], const MapPoint(x: 2, y: 0)),
        isFalse,
      );
      expect(polygonContains(const [], MapPoint.zero), isFalse);
    });
  });

  group('distanceToBoundary', () {
    test('from outside, to the nearest side', () {
      expect(
        distanceToBoundary(square, const MapPoint(x: 6, y: 2)),
        closeTo(2, 1e-9),
      );
    });

    test('from outside, to the nearest corner', () {
      expect(
        distanceToBoundary(square, const MapPoint(x: 7, y: 8)),
        closeTo(5, 1e-9),
      );
    });

    test('from inside, to the nearest side', () {
      expect(
        distanceToBoundary(square, const MapPoint(x: 1, y: 2)),
        closeTo(1, 1e-9),
      );
    });

    test('in the notch of an L it is the distance to the nearest side', () {
      expect(
        distanceToBoundary(ell, const MapPoint(x: 2, y: 2)),
        closeTo(1, 1e-9),
      );
    });

    test('in the notch, beyond the inner corner, it is the distance to it', () {
      expect(
        distanceToBoundary(ell, const MapPoint(x: 1.5, y: 1.5)),
        closeTo(0.5, 1e-9),
      );
    });

    test('on the boundary it is zero', () {
      expect(
        distanceToBoundary(square, const MapPoint(x: 4, y: 2)),
        closeTo(0, 1e-9),
      );
    });
  });

  group('polygonEdges', () {
    test('goes through every side and closes the polygon', () {
      final edges = polygonEdges(square).toList();

      expect(edges, hasLength(4));
      expect(edges.first, (square[0], square[1]));
      expect(edges.last, (square[3], square[0]));
    });
  });
}
