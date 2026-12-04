import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/footprint.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

void main() {
  Matcher near(MapPoint p) => predicate<MapPoint>(
    (v) => (v.x - p.x).abs() < 1e-9 && (v.y - p.y).abs() < 1e-9,
    'is near (${p.x}, ${p.y})',
  );

  const square = Footprint.polygon(
    points: [
      MapPoint(x: 2, y: 2),
      MapPoint(x: 4, y: 2),
      MapPoint(x: 4, y: 4),
      MapPoint(x: 2, y: 4),
    ],
  );

  group('a polygon', () {
    test('has its nearest point on a side when the point is beside it', () {
      expect(
        square.nearestPoint(const MapPoint(x: 3, y: 0)),
        near(const MapPoint(x: 3, y: 2)),
      );
    });

    test('has its nearest point on a corner when the point is beyond it', () {
      expect(
        square.nearestPoint(MapPoint.zero),
        near(const MapPoint(x: 2, y: 2)),
      );
    });

    test('has the point itself when the point is inside', () {
      const inside = MapPoint(x: 3, y: 3);

      expect(square.nearestPoint(inside), near(inside));
    });

    test('has the point itself when the point is on a side', () {
      const onSide = MapPoint(x: 2, y: 3);

      expect(square.nearestPoint(onSide), near(onSide));
    });

    test('of a single point is that point', () {
      const one = Footprint.polygon(points: [MapPoint(x: 5, y: 5)]);

      expect(
        one.nearestPoint(MapPoint.zero),
        near(const MapPoint(x: 5, y: 5)),
      );
    });

    test('with no points has no nearest point', () {
      const none = Footprint.polygon(points: []);

      expect(none.nearestPoint(MapPoint.zero), isNull);
    });
  });

  group('a circle', () {
    const circle = Footprint.circle(centre: MapPoint(x: 5, y: 5), radius: 0.5);

    test('has its nearest point on its edge, towards the point', () {
      expect(
        circle.nearestPoint(const MapPoint(x: 0, y: 5)),
        near(const MapPoint(x: 4.5, y: 5)),
      );
    });

    test('has it on the edge in any direction', () {
      final nearest = circle.nearestPoint(const MapPoint(x: 8, y: 9))!;

      final fromCentre = math.sqrt(
        math.pow(nearest.x - 5, 2) + math.pow(nearest.y - 5, 2),
      );
      expect(fromCentre, closeTo(0.5, 1e-9));
    });

    test('has the point itself when the point is inside', () {
      const inside = MapPoint(x: 5.2, y: 5.1);

      expect(circle.nearestPoint(inside), near(inside));
    });

    test('has the point itself when the point is on the edge', () {
      const onEdge = MapPoint(x: 5.5, y: 5);

      expect(circle.nearestPoint(onEdge), near(onEdge));
    });

    test('has the point itself when the point is the centre', () {
      const centre = MapPoint(x: 5, y: 5);

      expect(circle.nearestPoint(centre), near(centre));
    });

    test('with no radius is its centre', () {
      const point = Footprint.circle(centre: MapPoint(x: 1, y: 2), radius: 0);

      expect(
        point.nearestPoint(const MapPoint(x: 4, y: 6)),
        near(const MapPoint(x: 1, y: 2)),
      );
    });
  });
}
