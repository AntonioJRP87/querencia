import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/services/map_validator.dart';

void main() {
  const validator = MapValidator();

  const rules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
    cameraMarginTiles: 2,
  );

  const house = MapObject(
    id: 1,
    name: 'casa',
    graphicId: 1,
    base: MapPoint(x: 4, y: 5),
    order: 0,
  );

  const tree = MapObject(
    id: 2,
    name: 'arbol',
    graphicId: 2,
    base: MapPoint(x: 8, y: 3),
    order: 1,
  );

  const wall = CollisionShape(
    points: [
      MapPoint(x: 4, y: 4),
      MapPoint(x: 6, y: 4),
      MapPoint(x: 6, y: 6),
      MapPoint(x: 4, y: 6),
    ],
  );

  const valid = MapDocument(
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
    objects: [house, tree],
    collisions: [wall],
    start: MapPoint(x: 2, y: 2),
  );

  DesignDataIssue issue(String path, String reason) => DesignDataIssue(
    file: 'mapa_prueba.tmx',
    path: path,
    reason: reason,
  );

  List<DesignDataIssue> check(
    MapDocument document, {
    MapRules mapRules = rules,
    bool requireStart = false,
  }) => validator.validate(document, mapRules, requireStart: requireStart);

  group('a valid map', () {
    test('has no issues', () {
      expect(check(valid), isEmpty);
    });

    test('has no issues when the start is required and it has one', () {
      expect(check(valid, requireStart: true), isEmpty);
    });

    test('with an empty layer of collisions is valid', () {
      expect(check(valid.copyWith(collisions: const [])), isEmpty);
    });

    test('with no objects is valid', () {
      expect(check(valid.copyWith(objects: const [])), isEmpty);
    });

    test('does not have to be a square', () {
      expect(
        check(valid.copyWith(widthInTiles: 20, heightInTiles: 7)),
        isEmpty,
      );
    });

    test('without a start is valid if the start is not required', () {
      expect(check(valid.copyWith(start: null)), isEmpty);
    });
  });

  group('the layout', () {
    test('an orthogonal map is not isometric', () {
      expect(
        check(valid.copyWith(orientation: MapOrientation.orthogonal)),
        [issue('orientation', 'must be isometric but is orthogonal')],
      );
    });

    test('any other layout is not isometric either', () {
      expect(
        check(valid.copyWith(orientation: MapOrientation.other)),
        [issue('orientation', 'must be isometric but is other')],
      );
    });
  });

  group('the tile of the file', () {
    test('a tile of the logical size is not the one of the file', () {
      expect(
        check(valid.copyWith(tileWidth: 128, tileHeight: 64)),
        [
          issue('tilewidth', 'must be 256 but is 128'),
          issue('tileheight', 'must be 128 but is 64'),
        ],
      );
    });

    test('only the width wrong gives one issue', () {
      expect(
        check(valid.copyWith(tileWidth: 300)),
        [issue('tilewidth', 'must be 256 but is 300')],
      );
    });

    test('only the height wrong gives one issue', () {
      expect(
        check(valid.copyWith(tileHeight: 100)),
        [issue('tileheight', 'must be 128 but is 100')],
      );
    });

    test(
      'it follows the rules: with a scale of 1 the file tile is 128 × 64',
      () {
        final noScale = rules.copyWith(renderScale: 1);

        expect(check(valid, mapRules: noScale), [
          issue('tilewidth', 'must be 128 but is 256'),
          issue('tileheight', 'must be 64 but is 128'),
        ]);
        expect(
          check(
            valid.copyWith(tileWidth: 128, tileHeight: 64),
            mapRules: noScale,
          ),
          isEmpty,
        );
      },
    );
  });

  group('the layers', () {
    MapDocument without(String name) => valid.copyWith(
      layers: [
        for (final l in valid.layers)
          if (l.name != name) l,
      ],
    );

    test('a layer of the ground that is missing', () {
      expect(check(without('suelo')), [issue('layer "suelo"', 'is required')]);
    });

    test('a layer of objects that is missing', () {
      expect(
        check(without('objetos')),
        [issue('layer "objetos"', 'is required')],
      );
    });

    test('a layer of collisions that is missing', () {
      expect(
        check(without('colisiones')),
        [issue('layer "colisiones"', 'is required')],
      );
    });

    test('a ground that is not made of tiles', () {
      final document = valid.copyWith(
        layers: [
          const MapLayerInfo(name: 'suelo', kind: MapLayerKind.objects),
          valid.layers[1],
          valid.layers[2],
        ],
      );

      expect(check(document), [
        issue(
          'layer "suelo"',
          'must be a layer of tiles but is a layer of objects',
        ),
      ]);
    });

    test('collisions that are not objects', () {
      final document = valid.copyWith(
        layers: [
          valid.layers[0],
          valid.layers[1],
          const MapLayerInfo(name: 'colisiones', kind: MapLayerKind.tiles),
        ],
      );

      expect(check(document), [
        issue(
          'layer "colisiones"',
          'must be a layer of objects but is a layer of tiles',
        ),
      ]);
    });

    test('a layer of another kind is not what is asked for', () {
      final document = valid.copyWith(
        layers: [
          const MapLayerInfo(name: 'suelo', kind: MapLayerKind.other),
          valid.layers[1],
          valid.layers[2],
        ],
      );

      expect(
        check(document).single.reason,
        contains('must be a layer of tiles'),
      );
    });

    test('the names are exact: a different case is another layer', () {
      final document = valid.copyWith(
        layers: [
          const MapLayerInfo(name: 'Suelo', kind: MapLayerKind.tiles),
          valid.layers[1],
          valid.layers[2],
        ],
      );

      expect(check(document), [issue('layer "suelo"', 'is required')]);
    });

    test('with no layers at all, the three are missing', () {
      expect(check(valid.copyWith(layers: const [])), [
        issue('layer "suelo"', 'is required'),
        issue('layer "objetos"', 'is required'),
        issue('layer "colisiones"', 'is required'),
      ]);
    });

    test('other layers are allowed', () {
      final document = valid.copyWith(
        layers: [
          ...valid.layers,
          const MapLayerInfo(name: 'decoracion', kind: MapLayerKind.tiles),
        ],
      );

      expect(check(document), isEmpty);
    });
  });

  group('the images', () {
    test('an image that does not exist', () {
      expect(
        check(valid.copyWith(missingImages: ['casa.png'])),
        [issue('image "casa.png"', 'does not exist')],
      );
    });

    test('every missing image is reported', () {
      expect(
        check(valid.copyWith(missingImages: ['casa.png', 'suelo.png'])),
        [
          issue('image "casa.png"', 'does not exist'),
          issue('image "suelo.png"', 'does not exist'),
        ],
      );
    });
  });

  group('the objects', () {
    test('an object with no image', () {
      final document = valid.copyWith(
        objects: [house, tree.copyWith(graphicId: null)],
      );

      expect(
        check(document),
        [issue('objetos["arbol"]', 'has no image')],
      );
    });

    test('an object with no name is told by its number', () {
      final document = valid.copyWith(
        objects: [house.copyWith(id: 7, name: '', graphicId: null)],
      );

      expect(check(document), [issue('objetos[#7]', 'has no image')]);
    });
  });

  group('the blocked zones', () {
    test('a shape of two points', () {
      final document = valid.copyWith(
        collisions: [
          wall,
          const CollisionShape(
            points: [MapPoint(x: 1, y: 1), MapPoint(x: 2, y: 2)],
          ),
        ],
      );

      expect(check(document), [
        issue('colisiones[1]', 'needs at least 3 points but has 2'),
      ]);
    });

    test('a shape of no points', () {
      final document = valid.copyWith(
        collisions: [const CollisionShape(points: [])],
      );

      expect(check(document), [
        issue('colisiones[0]', 'needs at least 3 points but has 0'),
      ]);
    });

    test('a triangle is enough', () {
      final document = valid.copyWith(
        collisions: [
          const CollisionShape(
            points: [
              MapPoint(x: 1, y: 1),
              MapPoint(x: 2, y: 1),
              MapPoint.zero,
            ],
          ),
        ],
      );

      expect(check(document), isEmpty);
    });
  });

  group('the start of the test object', () {
    test('is required when it is asked for', () {
      expect(
        check(valid.copyWith(start: null), requireStart: true),
        [issue('inicio', 'is required: it is where the test object starts')],
      );
    });

    test('inside a blocked zone is not allowed', () {
      expect(
        check(valid.copyWith(start: const MapPoint(x: 5, y: 5))),
        [issue('inicio', 'is inside a blocked zone')],
      );
    });

    test(
      'so close to a blocked zone that the base touches it is not allowed',
      () {
        // The base has a radius of 0.25: at 0.1 from the wall it overlaps it.
        expect(
          check(valid.copyWith(start: const MapPoint(x: 3.9, y: 5))),
          [issue('inicio', 'is inside a blocked zone')],
        );
      },
    );

    test('just far enough from a blocked zone is allowed', () {
      expect(
        check(valid.copyWith(start: const MapPoint(x: 3.7, y: 5))),
        isEmpty,
      );
    });

    test('the radius comes from the rules', () {
      final wide = rules.copyWith(testObjectBaseTiles: 2);

      expect(
        check(
          valid.copyWith(start: const MapPoint(x: 3.7, y: 5)),
          mapRules: wide,
        ),
        [issue('inicio', 'is inside a blocked zone')],
      );
    });

    test('outside the map is not allowed', () {
      expect(
        check(valid.copyWith(start: const MapPoint(x: 13, y: 2))),
        [issue('inicio', 'is outside the map')],
      );
      expect(
        check(valid.copyWith(start: const MapPoint(x: 2, y: -1))),
        [issue('inicio', 'is outside the map')],
      );
    });

    test('in a map that is not a square, the width and the height are not '
        'mixed up', () {
      final wide = valid.copyWith(widthInTiles: 20, heightInTiles: 7);

      // 15 is beyond the height (7) but inside the width (20).
      expect(check(wide.copyWith(start: const MapPoint(x: 15, y: 2))), isEmpty);
      expect(
        check(wide.copyWith(start: const MapPoint(x: 2, y: 9))),
        [issue('inicio', 'is outside the map')],
      );
      expect(
        check(wide.copyWith(start: const MapPoint(x: 21, y: 2))),
        [issue('inicio', 'is outside the map')],
      );
    });

    test('on the very edge of the map is still inside', () {
      expect(
        check(valid.copyWith(start: const MapPoint(x: 12, y: 12))),
        isEmpty,
      );
      expect(check(valid.copyWith(start: MapPoint.zero)), isEmpty);
    });

    test('if it is not required but it is blocked, it is still reported', () {
      expect(
        check(valid.copyWith(start: const MapPoint(x: 5, y: 5))),
        isNotEmpty,
      );
    });

    test('a shape of fewer than three points does not block it', () {
      final document = valid.copyWith(
        collisions: [
          const CollisionShape(
            points: [MapPoint(x: 2, y: 2), MapPoint(x: 2.1, y: 2)],
          ),
        ],
      );

      // The shape is reported, but the start is not.
      expect(check(document), [
        issue('colisiones[0]', 'needs at least 3 points but has 2'),
      ]);
    });
  });

  group('everything that is wrong, at once and in order', () {
    test('lists every issue with the name of the file', () {
      final broken = valid.copyWith(
        fileName: 'otro.tmx',
        orientation: MapOrientation.orthogonal,
        tileWidth: 128,
        layers: [valid.layers[0]],
        missingImages: ['casa.png'],
        objects: [house.copyWith(graphicId: null)],
        collisions: [
          const CollisionShape(points: [MapPoint.zero]),
        ],
        start: const MapPoint(x: 20, y: 20),
      );

      final issues = check(broken, requireStart: true);

      expect(
        issues.map((i) => '${i.path}: ${i.reason}'),
        [
          'orientation: must be isometric but is orthogonal',
          'tilewidth: must be 256 but is 128',
          'layer "objetos": is required',
          'layer "colisiones": is required',
          'image "casa.png": does not exist',
          'objetos["casa"]: has no image',
          'colisiones[0]: needs at least 3 points but has 1',
          'inicio: is outside the map',
        ],
      );
      expect(issues.map((i) => i.file).toSet(), {'otro.tmx'});
    });
  });
}
