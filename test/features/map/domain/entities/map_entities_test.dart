import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/entities/walkable_area.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';

void main() {
  const rules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
    cameraMarginTiles: 2,
    cameraMarginVerticalTiles: 2,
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

    test('the margin of the camera is in heights of tile, in pixels', () {
      expect(rules.cameraMarginPx, 128);
      expect(rules.copyWith(cameraMarginTiles: 1.5).cameraMarginPx, 96);
      expect(rules.cameraMarginVerticalPx, 128);
      expect(
        rules.copyWith(cameraMarginVerticalTiles: 1.5).cameraMarginVerticalPx,
        96,
      );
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

  group('MapDocument of a staggered map', () {
    const document = MapDocument(
      fileName: 'a.tmx',
      orientation: MapOrientation.staggered,
      tileWidth: 256,
      tileHeight: 128,
      widthInTiles: 48,
      heightInTiles: 36,
      layers: [],
      objects: [],
      collisions: [],
    );

    test('has a staggered layout and no axis nor walkable zone by default', () {
      expect(document.orientation, MapOrientation.staggered);
      expect(document.staggerAxis, isNull);
      expect(document.walkableRect, isNull);
    });

    test(
      'keeps the axis, the walkable zone and the alignments it is given',
      () {
        const rect = ScreenRect(left: 128, top: 128, right: 6080, bottom: 1056);

        final full = document.copyWith(
          staggerAxis: MapStaggerAxis.rows,
          walkableRect: rect,
          badAlignments: ['objetos'],
        );

        expect(full.staggerAxis, MapStaggerAxis.rows);
        expect(full.walkableRect, rect);
        expect(full.badAlignments, ['objetos']);
        expect(full, isNot(document));
      },
    );

    test('has no walkable zone and no bad alignment by default', () {
      expect(document.walkableRect, isNull);
      expect(document.badAlignments, isEmpty);
      expect(document.walkableAreaFor(rules), isNull);
    });

    test('works out its walkable zone in pixels of the screen', () {
      // The file is drawn twice as big as the screen.
      final area = document
          .copyWith(
            walkableRect: const ScreenRect(
              left: 256,
              top: 256,
              right: 12160,
              bottom: 2112,
            ),
          )
          .walkableAreaFor(rules)!;

      expect(
        area.screenRect,
        const ScreenRect(left: 128, top: 128, right: 6080, bottom: 1056),
      );
      expect(area.bounds.x0, closeTo(3, 1e-9));
      expect(area.bounds.y1, closeTo(15.5, 1e-9));
    });

    test('the two axes of a staggered map are told apart', () {
      expect(MapStaggerAxis.values, [
        MapStaggerAxis.rows,
        MapStaggerAxis.columns,
      ]);
    });
  });

  group('WorldMap and its limits', () {
    const plain = WorldMap(
      fileName: 'a.tmx',
      widthInTiles: 12,
      heightInTiles: 10,
      rules: rules,
      objects: [],
      collisions: [wall],
    );
    final projection = IsometricProjection.forStaggered(rules: rules);
    final area = WalkableArea.fromScreenRect(
      const ScreenRect(left: 128, top: 128, right: 6080, bottom: 1056),
      projection,
    );

    test('without a walkable zone the limits are the whole map', () {
      expect(plain.walkable, isNull);
      expect(
        plain.bounds,
        const MapBounds(x0: 0, y0: 0, x1: 12, y1: 10),
      );
    });

    test('without a walkable zone the blocked zones are the collisions', () {
      expect(plain.blockedZones, [wall]);
    });

    test('with one, the limits are the box of the zone', () {
      final map = plain.copyWith(walkable: area);

      expect(map.bounds, area.bounds);
    });

    test(
      'with one, the blocked zones are the collisions and the triangles',
      () {
        final map = plain.copyWith(walkable: area);

        expect(map.blockedZones, [wall, ...area.blockedTriangles]);
        expect(map.blockedZones, hasLength(5));
        // What is in the file stays as it was.
        expect(map.collisions, [wall]);
      },
    );

    test('an isometric map does not get any triangle', () {
      expect(plain.blockedZones, hasLength(1));
    });

    test('the blocked zones of a map without collisions are the triangles', () {
      final map = plain.copyWith(walkable: area, collisions: []);

      expect(map.blockedZones, area.blockedTriangles);
    });
  });

  group('WorldMap and what is inside it', () {
    const plain = WorldMap(
      fileName: 'a.tmx',
      widthInTiles: 12,
      heightInTiles: 10,
      rules: rules,
      objects: [],
      collisions: [],
    );

    test('an isometric map has no drawing of its own', () {
      expect(plain.drawing, isNull);
    });

    test('an isometric map contains the points of its rectangle', () {
      expect(plain.contains(const MapPoint(x: 5, y: 5)), isTrue);
      expect(plain.contains(MapPoint.zero), isTrue);
      expect(plain.contains(const MapPoint(x: 12, y: 10)), isTrue);
      expect(plain.contains(const MapPoint(x: -0.01, y: 5)), isFalse);
      expect(plain.contains(const MapPoint(x: 5, y: 10.01)), isFalse);
      expect(plain.contains(const MapPoint(x: 12.01, y: 5)), isFalse);
    });

    test('a staggered map contains the points of its drawing', () {
      final projection = IsometricProjection.forStaggered(rules: rules);
      final staggered = plain.copyWith(
        drawing: const ScreenRect(left: 0, top: 0, right: 6208, bottom: 1184),
      );

      expect(
        staggered.contains(
          projection.toMap(const ScreenPoint(x: 3000, y: 600)),
        ),
        isTrue,
      );
      expect(
        staggered.contains(projection.toMap(const ScreenPoint(x: 0, y: 0))),
        isTrue,
      );
      expect(
        staggered.contains(
          projection.toMap(const ScreenPoint(x: 6208, y: 1184)),
        ),
        isTrue,
      );
      expect(
        staggered.contains(projection.toMap(const ScreenPoint(x: -1, y: 600))),
        isFalse,
      );
      expect(
        staggered.contains(
          projection.toMap(const ScreenPoint(x: 6209, y: 600)),
        ),
        isFalse,
      );
      expect(
        staggered.contains(projection.toMap(const ScreenPoint(x: 100, y: -1))),
        isFalse,
      );
      expect(
        staggered.contains(
          projection.toMap(const ScreenPoint(x: 100, y: 1185)),
        ),
        isFalse,
      );
    });

    test('keeps the drawing it is given', () {
      const drawing = ScreenRect(left: 0, top: 0, right: 10, bottom: 10);

      expect(plain.copyWith(drawing: drawing).drawing, drawing);
    });
  });

  group('MapDocument and its drawing', () {
    const document = MapDocument(
      fileName: 'a.tmx',
      orientation: MapOrientation.staggered,
      tileWidth: 256,
      tileHeight: 128,
      widthInTiles: 48,
      heightInTiles: 36,
      layers: [],
      objects: [],
      collisions: [],
    );

    test('a staggered map is drawn with its columns and half rows', () {
      // 48 columns of 128 px and half a column of the shift; 36 rows of half
      // a tile high and half a row more.
      expect(
        document.drawingFor(rules),
        const ScreenRect(left: 0, top: 0, right: 6208, bottom: 1184),
      );
    });

    test('an isometric map has none', () {
      expect(
        document
            .copyWith(orientation: MapOrientation.isometric)
            .drawingFor(
              rules,
            ),
        isNull,
      );
    });
  });
}
