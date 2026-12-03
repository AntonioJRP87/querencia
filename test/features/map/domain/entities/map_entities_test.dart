import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';

void main() {
  const rules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
  );

  const house = MapObject(
    id: 1,
    name: 'casa',
    graphicId: 7,
    base: MapPoint(x: 4, y: 5),
    order: 0,
  );

  const wall = CollisionShape(
    points: [
      MapPoint(x: 1, y: 1),
      MapPoint(x: 2, y: 1),
      MapPoint(x: 2, y: 2),
      MapPoint(x: 1, y: 2),
    ],
  );

  group('MapPoint and ScreenPoint', () {
    test('compare by value', () {
      expect(const MapPoint(x: 1, y: 2), const MapPoint(x: 1, y: 2));
      expect(const MapPoint(x: 1, y: 2), isNot(const MapPoint(x: 2, y: 1)));
      expect(const ScreenPoint(x: 3, y: 4), const ScreenPoint(x: 3, y: 4));
      expect(
        const ScreenPoint(x: 3, y: 4),
        isNot(const ScreenPoint(x: 4, y: 3)),
      );
    });

    test('a point of the map is never the same as one of the screen', () {
      expect(
        const MapPoint(x: 1, y: 2) as Object,
        isNot(const ScreenPoint(x: 1, y: 2)),
      );
    });

    test('the origin is a point like any other', () {
      // The test is about the constant being the origin, so it is spelled out.
      // ignore: use_named_constants
      expect(MapPoint.zero, const MapPoint(x: 0, y: 0));
    });
  });

  group('MapRules', () {
    test('compare by value', () {
      expect(rules, rules.copyWith());
      expect(rules, isNot(rules.copyWith(renderScale: 1)));
    });

    test('the tile of the file is the logical one times the scale', () {
      expect(rules.fileTileWidth, 256);
      expect(rules.fileTileHeight, 128);
    });

    test('the test object is as wide as its base, so it has half of it as '
        'radius', () {
      expect(rules.testObjectRadius, 0.25);
    });
  });

  group('MapObject and CollisionShape', () {
    test('compare by value', () {
      expect(house, house.copyWith());
      expect(house, isNot(house.copyWith(name: 'arbol')));
      expect(wall, wall.copyWith());
      expect(
        wall,
        isNot(wall.copyWith(points: [MapPoint.zero])),
      );
    });

    test('an object may have no graphic: the validator reports it', () {
      const nothing = MapObject(
        id: 2,
        name: 'vacio',
        base: MapPoint.zero,
        order: 1,
      );

      expect(nothing.graphicId, isNull);
    });
  });

  group('MapDocument', () {
    const document = MapDocument(
      fileName: 'mapa_prueba.tmx',
      orientation: MapOrientation.isometric,
      tileWidth: 256,
      tileHeight: 128,
      widthInTiles: 12,
      heightInTiles: 12,
      layers: [
        MapLayerInfo(name: 'suelo', kind: MapLayerKind.tiles),
        MapLayerInfo(name: 'objetos', kind: MapLayerKind.objects),
        MapLayerInfo(name: 'colisiones', kind: MapLayerKind.objects),
      ],
      objects: [house],
      collisions: [wall],
    );

    test('compares by value, with its lists', () {
      expect(document, document.copyWith());
      expect(document, isNot(document.copyWith(tileWidth: 128)));
      expect(
        document,
        isNot(document.copyWith(orientation: MapOrientation.orthogonal)),
      );
    });

    test('by default nothing is missing and there is no start', () {
      expect(document.missingImages, isEmpty);
      expect(document.start, isNull);
    });

    test('finds a layer by its name', () {
      expect(
        document.layerNamed('colisiones'),
        const MapLayerInfo(name: 'colisiones', kind: MapLayerKind.objects),
      );
      expect(document.layerNamed('no existe'), isNull);
    });
  });

  group('WorldMap', () {
    const map = WorldMap(
      fileName: 'mapa_prueba.tmx',
      widthInTiles: 12,
      heightInTiles: 12,
      rules: rules,
      objects: [house],
      collisions: [wall],
      start: MapPoint(x: 6, y: 6),
    );

    test('compares by value, with its lists', () {
      expect(map, map.copyWith());
      expect(map, isNot(map.copyWith(widthInTiles: 8)));
      expect(map, isNot(map.copyWith(objects: const [])));
    });

    test('may have no start', () {
      expect(map.copyWith(start: null).start, isNull);
    });
  });
}
