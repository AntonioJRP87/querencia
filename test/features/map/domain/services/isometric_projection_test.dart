import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';

void main() {
  const rules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
  );

  /// A map of 12 × 12 tiles: the one of the tests and of the first version.
  final projection = IsometricProjection.forMap(
    rules: rules,
    heightInTiles: 12,
  );

  Matcher near(ScreenPoint p) => predicate<ScreenPoint>(
    (v) => (v.x - p.x).abs() < 1e-9 && (v.y - p.y).abs() < 1e-9,
    'is near (${p.x}, ${p.y})',
  );

  Matcher nearMap(MapPoint p) => predicate<MapPoint>(
    (v) => (v.x - p.x).abs() < 1e-9 && (v.y - p.y).abs() < 1e-9,
    'is near (${p.x}, ${p.y})',
  );

  group('to the screen', () {
    test('the four corners of a map of 12 × 12', () {
      expect(
        projection.toScreen(MapPoint.zero),
        near(const ScreenPoint(x: 768, y: 0)),
      );
      expect(
        projection.toScreen(const MapPoint(x: 12, y: 0)),
        near(const ScreenPoint(x: 1536, y: 384)),
      );
      expect(
        projection.toScreen(const MapPoint(x: 0, y: 12)),
        near(const ScreenPoint(x: 0, y: 384)),
      );
      expect(
        projection.toScreen(const MapPoint(x: 12, y: 12)),
        near(const ScreenPoint(x: 768, y: 768)),
      );
    });

    test('a step in x goes right and down, half a tile each way', () {
      final from = projection.toScreen(const MapPoint(x: 3, y: 3));
      final to = projection.toScreen(const MapPoint(x: 4, y: 3));

      expect(to.x - from.x, 64);
      expect(to.y - from.y, 32);
    });

    test('a step in y goes left and down, half a tile each way', () {
      final from = projection.toScreen(const MapPoint(x: 3, y: 3));
      final to = projection.toScreen(const MapPoint(x: 3, y: 4));

      expect(to.x - from.x, -64);
      expect(to.y - from.y, 32);
    });

    test('what is further from the camera is higher on the screen', () {
      final near = projection.toScreen(const MapPoint(x: 8, y: 8));
      final far = projection.toScreen(const MapPoint(x: 2, y: 2));

      expect(far.y, lessThan(near.y));
    });

    test('the origin moves with the height of the map', () {
      final small = IsometricProjection.forMap(rules: rules, heightInTiles: 8);

      expect(
        small.toScreen(MapPoint.zero),
        near(const ScreenPoint(x: 512, y: 0)),
      );
    });

    test('a bigger logical tile scales everything', () {
      final big = IsometricProjection.forMap(
        rules: rules.copyWith(tileWidth: 256, tileHeight: 128),
        heightInTiles: 12,
      );

      expect(
        big.toScreen(const MapPoint(x: 12, y: 12)),
        near(const ScreenPoint(x: 1536, y: 1536)),
      );
    });
  });

  group('back to the map', () {
    test('the corners go back to where they were', () {
      expect(
        projection.toMap(const ScreenPoint(x: 768, y: 0)),
        nearMap(MapPoint.zero),
      );
      expect(
        projection.toMap(const ScreenPoint(x: 1536, y: 384)),
        nearMap(const MapPoint(x: 12, y: 0)),
      );
      expect(
        projection.toMap(const ScreenPoint(x: 0, y: 384)),
        nearMap(const MapPoint(x: 0, y: 12)),
      );
      expect(
        projection.toMap(const ScreenPoint(x: 768, y: 768)),
        nearMap(const MapPoint(x: 12, y: 12)),
      );
    });

    test('there and back again gives the same point, inside the map or '
        'outside it', () {
      const points = [
        MapPoint.zero,
        MapPoint(x: 6, y: 6),
        MapPoint(x: 3.25, y: 8.75),
        MapPoint(x: 11.999, y: 0.001),
        MapPoint(x: -2, y: 14),
        MapPoint(x: 0.5, y: 0.5),
      ];

      for (final point in points) {
        expect(
          projection.toMap(projection.toScreen(point)),
          nearMap(point),
          reason: '$point',
        );
      }
    });

    test('the other way round too: from the screen to the map and back', () {
      const points = [
        ScreenPoint(x: 100, y: 50),
        ScreenPoint(x: 768, y: 400),
        ScreenPoint(x: 1500, y: 700),
        ScreenPoint(x: -30, y: -10),
      ];

      for (final point in points) {
        expect(
          projection.toScreen(projection.toMap(point)),
          near(point),
          reason: '$point',
        );
      }
    });

    test('works with another height of map and another tile', () {
      final other = IsometricProjection.forMap(
        rules: rules.copyWith(tileWidth: 256, tileHeight: 128),
        heightInTiles: 5,
      );
      const point = MapPoint(x: 2.5, y: 4.25);

      expect(other.toMap(other.toScreen(point)), nearMap(point));
    });
  });
}
