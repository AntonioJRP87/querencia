import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/entities/walkable_area.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/features/map/domain/services/polygon_geometry.dart';

void main() {
  const rules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
    cameraMarginTiles: 2,
    cameraMarginVerticalTiles: 2,
  );
  final projection = IsometricProjection.forStaggered(rules: rules);

  /// The walkable zone of the big test map: the map of 6208 × 1184 px with a
  /// border of 128 px.
  const bigRect = ScreenRect(left: 128, top: 128, right: 6080, bottom: 1056);

  Matcher nearMap(double x, double y) => predicate<MapPoint>(
    (p) => (p.x - x).abs() < 1e-9 && (p.y - y).abs() < 1e-9,
    'is near ($x, $y)',
  );

  double shoelace(List<MapPoint> points) {
    var sum = 0.0;
    for (var i = 0; i < points.length; i++) {
      final a = points[i];
      final b = points[(i + 1) % points.length];
      sum += a.x * b.y - b.x * a.y;
    }
    return sum.abs() / 2;
  }

  group('ScreenRect', () {
    const rect = ScreenRect(left: 10, top: 20, right: 110, bottom: 70);

    test('has the size that its sides say', () {
      expect(rect.width, 100);
      expect(rect.height, 50);
    });

    test('contains the points inside it and on its sides, not outside', () {
      expect(rect.contains(const ScreenPoint(x: 50, y: 40)), isTrue);
      expect(rect.contains(const ScreenPoint(x: 10, y: 20)), isTrue);
      expect(rect.contains(const ScreenPoint(x: 110, y: 70)), isTrue);
      expect(rect.contains(const ScreenPoint(x: 9.9, y: 40)), isFalse);
      expect(rect.contains(const ScreenPoint(x: 50, y: 70.1)), isFalse);
    });

    test('compare by value', () {
      expect(rect, rect.copyWith());
      expect(rect, isNot(rect.copyWith(left: 11)));
    });
  });

  group('MapBounds', () {
    const bounds = MapBounds(x0: -2, y0: 1, x1: 6, y1: 4);

    test('has the size that its sides say', () {
      expect(bounds.width, 8);
      expect(bounds.height, 3);
    });

    test('contains the points inside it and on its sides, not outside', () {
      expect(bounds.contains(const MapPoint(x: 0, y: 2)), isTrue);
      expect(bounds.contains(const MapPoint(x: -2, y: 1)), isTrue);
      expect(bounds.contains(const MapPoint(x: 6, y: 4)), isTrue);
      expect(bounds.contains(const MapPoint(x: 6.1, y: 2)), isFalse);
      expect(bounds.contains(const MapPoint(x: 0, y: 0.9)), isFalse);
    });

    test('compare by value', () {
      expect(bounds, bounds.copyWith());
      expect(bounds, isNot(bounds.copyWith(y1: 5)));
    });
  });

  group('the corners of a walkable zone', () {
    test('of a small rectangle, in tiles', () {
      final area = WalkableArea.fromScreenRect(
        const ScreenRect(left: 0, top: 0, right: 256, bottom: 128),
        projection,
      );

      expect(area.a, nearMap(0, 0));
      expect(area.b, nearMap(2, -2));
      expect(area.c, nearMap(4, 0));
      expect(area.d, nearMap(2, 2));
    });

    test('of the zone of the big map', () {
      final area = WalkableArea.fromScreenRect(bigRect, projection);

      expect(area.a, nearMap(3, 1));
      expect(area.b, nearMap(49.5, -45.5));
      expect(area.c, nearMap(64, -31));
      expect(area.d, nearMap(17.5, 15.5));
    });

    test('are the same ones that the projection gives back', () {
      final area = WalkableArea.fromScreenRect(bigRect, projection);

      final back = projection.toScreen(area.c);

      expect(back.x, closeTo(6080, 1e-6));
      expect(back.y, closeTo(1056, 1e-6));
      expect(area.screenRect, bigRect);
    });
  });

  group('the bounds of a walkable zone', () {
    test('are the box of its four corners, in tiles', () {
      final area = WalkableArea.fromScreenRect(bigRect, projection);

      expect(area.bounds.x0, closeTo(3, 1e-9));
      expect(area.bounds.y0, closeTo(-45.5, 1e-9));
      expect(area.bounds.x1, closeTo(64, 1e-9));
      expect(area.bounds.y1, closeTo(15.5, 1e-9));
    });

    test('are touched, one by one, by the four corners', () {
      final area = WalkableArea.fromScreenRect(bigRect, projection);
      final box = area.bounds;

      expect(area.a.x, box.x0);
      expect(area.b.y, box.y0);
      expect(area.c.x, box.x1);
      expect(area.d.y, box.y1);
    });
  });

  group('the blocked triangles of a walkable zone', () {
    late WalkableArea area;
    late List<CollisionShape> triangles;

    setUp(() {
      area = WalkableArea.fromScreenRect(bigRect, projection);
      triangles = area.blockedTriangles;
    });

    test('are four, of three points each, one in every corner of the box', () {
      expect(triangles, hasLength(4));
      expect(triangles.map((t) => t.points.length), everyElement(3));
      final box = area.bounds;
      final corners = {
        MapPoint(x: box.x0, y: box.y0),
        MapPoint(x: box.x1, y: box.y0),
        MapPoint(x: box.x1, y: box.y1),
        MapPoint(x: box.x0, y: box.y1),
      };
      for (final corner in corners) {
        expect(
          triangles.where((t) => t.points.contains(corner)),
          hasLength(1),
          reason: '$corner',
        );
      }
    });

    test('and the zone together are exactly the box', () {
      final boxArea = area.bounds.width * area.bounds.height;
      final triangleArea = triangles
          .map((t) => shoelace(t.points))
          .reduce((a, b) => a + b);
      final zoneArea = shoelace([area.a, area.b, area.c, area.d]);

      expect(triangleArea + zoneArea, closeTo(boxArea, 1e-6));
      // The zone is 5952 × 928 px, and a tile of the map takes 4096 px².
      expect(zoneArea, closeTo(5952 * 928 / 4096, 1e-6));
    });

    test('leave the points of the zone free', () {
      final inside = [
        const ScreenPoint(x: 3000, y: 600),
        const ScreenPoint(x: 130, y: 130),
        const ScreenPoint(x: 6078, y: 1054),
        const ScreenPoint(x: 6078, y: 130),
        const ScreenPoint(x: 130, y: 1054),
      ].map(projection.toMap);

      for (final point in inside) {
        for (final triangle in triangles) {
          expect(
            polygonContains(triangle.points, point),
            isFalse,
            reason: '$point in ${triangle.points}',
          );
        }
      }
    });

    test('block the points of the box that are outside the zone', () {
      final box = area.bounds;
      // Just inside each corner of the box, which the zone does not reach.
      final outside = [
        MapPoint(x: box.x0 + 0.05, y: box.y0 + 0.05),
        MapPoint(x: box.x1 - 0.05, y: box.y0 + 0.05),
        MapPoint(x: box.x1 - 0.05, y: box.y1 - 0.05),
        MapPoint(x: box.x0 + 0.05, y: box.y1 - 0.05),
      ];

      for (final point in outside) {
        expect(
          triangles.where((t) => polygonContains(t.points, point)),
          hasLength(1),
          reason: '$point',
        );
        final screen = projection.toScreen(point);
        expect(bigRect.contains(screen), isFalse, reason: '$point');
      }
    });

    test('are the same however the zone is, with any sizes', () {
      final random = math.Random(4);
      for (var i = 0; i < 20; i++) {
        final left = random.nextDouble() * 300;
        final top = random.nextDouble() * 300;
        final rect = ScreenRect(
          left: left,
          top: top,
          right: left + 200 + random.nextDouble() * 4000,
          bottom: top + 100 + random.nextDouble() * 800,
        );
        final zone = WalkableArea.fromScreenRect(rect, projection);
        final boxArea = zone.bounds.width * zone.bounds.height;
        final triangleArea = zone.blockedTriangles
            .map((t) => shoelace(t.points))
            .reduce((a, b) => a + b);

        expect(
          triangleArea + shoelace([zone.a, zone.b, zone.c, zone.d]),
          closeTo(boxArea, 1e-6),
          reason: '$rect',
        );
      }
    });
  });

  group('WalkableArea', () {
    test('compare by value', () {
      final area = WalkableArea.fromScreenRect(bigRect, projection);

      expect(area, WalkableArea.fromScreenRect(bigRect, projection));
      expect(
        area,
        isNot(
          WalkableArea.fromScreenRect(
            const ScreenRect(left: 0, top: 0, right: 256, bottom: 128),
            projection,
          ),
        ),
      );
    });
  });
}
