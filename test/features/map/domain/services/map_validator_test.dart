import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/services/map_validator.dart';

void main() {
  const validator = MapValidator();

  const rules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
    cameraMarginTiles: 1,
    cameraMarginVerticalTiles: 1.5,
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
    bool requireWalkable = false,
  }) => validator.validate(
    document,
    mapRules,
    requireStart: requireStart,
    requireWalkable: requireWalkable,
  );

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
        [
          issue(
            'orientation',
            'must be isometric or staggered but is orthogonal',
          ),
        ],
      );
    });

    test('any other layout is not isometric either', () {
      expect(
        check(valid.copyWith(orientation: MapOrientation.other)),
        [issue('orientation', 'must be isometric or staggered but is other')],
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
          'orientation: must be isometric or staggered but is orthogonal',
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

  group('a staggered map', () {
    // 48 columns by 36 rows with the tile of the file at 256 × 128: it is
    // drawn 12416 × 2368 px (48 × 256 + 128 wide, 37 × 64 high). The zone has
    // to be 256 px of the file from every side: the margin of the camera
    // (1 tile of height at the sides, 1.5 above and below) plus the notches
    // of the edge (half a tile wide, half a row high).
    const zone = ScreenRect(left: 256, top: 256, right: 12160, bottom: 2112);

    final staggered = valid.copyWith(
      orientation: MapOrientation.staggered,
      staggerAxis: MapStaggerAxis.rows,
      widthInTiles: 48,
      heightInTiles: 36,
      layers: [
        ...valid.layers,
        const MapLayerInfo(name: 'limites', kind: MapLayerKind.objects),
      ],
      collisions: const [],
      objects: const [],
      // At (1000, 1000) px of the file: x = 1000 / 256 + 1000 / 128 and
      // y = 1000 / 128 - 1000 / 256.
      start: const MapPoint(x: 11.71875, y: 3.90625),
      walkableRect: zone,
    );

    test('is valid, with its start and its walkable zone required', () {
      expect(
        check(staggered, requireStart: true, requireWalkable: true),
        isEmpty,
      );
    });

    test('is valid without a walkable zone if it is not required', () {
      final plain = staggered.copyWith(
        walkableRect: null,
        layers: valid.layers,
        start: const MapPoint(x: 11.71875, y: 3.90625),
      );

      expect(check(plain), isEmpty);
    });

    test('has to be staggered along its rows', () {
      expect(
        check(staggered.copyWith(staggerAxis: MapStaggerAxis.columns)),
        [issue('staggeraxis', 'must shift rows (y) but shifts columns (x)')],
      );
      expect(
        check(staggered.copyWith(staggerAxis: null)),
        [issue('staggeraxis', 'is required for a staggered map')],
      );
    });

    test('the isometric map needs no axis', () {
      expect(check(valid), isEmpty);
    });

    test('a tileset with an alignment that cannot be placed is reported', () {
      expect(
        check(staggered.copyWith(badAlignments: ['objetos'])),
        [
          issue(
            'tileset "objetos"',
            'has an objectalignment that is not supported: use bottom or '
                'bottomleft',
          ),
        ],
      );
    });

    group('and its walkable zone', () {
      test('is required when asked for: the layer', () {
        final without = staggered.copyWith(
          walkableRect: null,
          layers: valid.layers,
        );

        expect(
          check(without, requireWalkable: true),
          [issue('layer "limites"', 'is required')],
        );
      });

      test('is required when asked for: the rectangle', () {
        expect(
          check(staggered.copyWith(walkableRect: null), requireWalkable: true),
          [issue('limites["transitable"]', 'is required')],
        );
      });

      test('the layer must be a layer of objects', () {
        final wrong = staggered.copyWith(
          layers: [
            ...valid.layers,
            const MapLayerInfo(name: 'limites', kind: MapLayerKind.tiles),
          ],
        );

        expect(
          check(wrong, requireWalkable: true),
          [
            issue(
              'layer "limites"',
              'must be a layer of objects but is a layer of tiles',
            ),
          ],
        );
      });

      test('is not asked for in a map that does not require it', () {
        expect(
          check(staggered.copyWith(walkableRect: null)),
          isEmpty,
        );
      });

      test('on an isometric map it cannot be required', () {
        expect(
          check(valid, requireWalkable: true),
          [
            issue(
              'orientation',
              'must be staggered to have a walkable zone',
            ),
            issue('layer "limites"', 'is required'),
          ],
        );
      });

      test('exactly at the margin from every side is valid', () {
        expect(
          check(
            staggered.copyWith(
              walkableRect: const ScreenRect(
                left: 256,
                top: 256,
                right: 12160,
                bottom: 2112,
              ),
            ),
            requireWalkable: true,
          ),
          isEmpty,
        );
      });

      test('the camera margin and the notches of the edge both count', () {
        // A margin of 2 tiles is 256 px of the file; the edge of a staggered
        // map has notches half a tile wide (128 px) and half a row high (64)
        // that the camera must not show.
        expect(
          check(
            staggered,
            mapRules: rules.copyWith(
              cameraMarginTiles: 2,
              cameraMarginVerticalTiles: 2,
            ),
            requireWalkable: true,
          ),
          [
            issue(
              'limites["transitable"]',
              'is too close to the edge of the map: '
                  '256 px from the left (at least 384), 256 px from the top '
                  '(at least 320), 256 px from the right (at least 384) and '
                  '256 px from the bottom (at least 320)',
            ),
          ],
        );
      });

      test('closer than the margin to one side is reported with the side', () {
        final close = staggered.copyWith(
          walkableRect: zone.copyWith(left: 100),
        );

        expect(
          check(close, requireWalkable: true),
          [
            issue(
              'limites["transitable"]',
              'is too close to the edge of the map: '
                  '100 px from the left (at least 256)',
            ),
          ],
        );
      });

      test('closer to several sides says every one', () {
        final close = staggered.copyWith(
          walkableRect: zone.copyWith(top: 50, right: 12400),
        );

        expect(
          check(close, requireWalkable: true),
          [
            issue(
              'limites["transitable"]',
              'is too close to the edge of the map: '
                  '50 px from the top (at least 256) and 16 px from the right '
                  '(at least 256)',
            ),
          ],
        );
      });

      test('sticking out of the map is reported too', () {
        final out = staggered.copyWith(
          walkableRect: zone.copyWith(bottom: 2400),
        );

        expect(
          check(out, requireWalkable: true).single.reason,
          contains('-32 px from the bottom'),
        );
      });

      test('with no size is reported', () {
        final flat = staggered.copyWith(
          walkableRect: zone.copyWith(right: 256),
        );

        expect(
          check(flat, requireWalkable: true),
          [issue('limites["transitable"]', 'needs a size above 0')],
        );
      });

      test('is checked when it is there even if it is not required', () {
        final close = staggered.copyWith(
          walkableRect: zone.copyWith(left: 100),
        );

        expect(check(close), hasLength(1));
      });

      test('is not checked against the margin if the tile is wrong', () {
        final wrongTile = staggered.copyWith(tileWidth: 128, tileHeight: 64);

        // The tile is reported; the zone is not judged with a made-up size.
        expect(
          check(wrongTile).map((i) => i.path),
          ['tilewidth', 'tileheight'],
        );
      });
    });

    group('and its start', () {
      test('inside the walkable zone is valid', () {
        expect(check(staggered, requireStart: true), isEmpty);
      });

      test('outside the walkable zone is reported', () {
        // At (100, 100) px, in the border.
        final border = staggered.copyWith(
          start: const MapPoint(
            x: 100 / 256 + 100 / 128,
            y: 100 / 128 - 100 / 256,
          ),
        );

        expect(
          check(border),
          [issue('inicio', 'is outside the walkable zone')],
        );
      });

      test('outside the map without a zone is reported', () {
        final far = staggered.copyWith(
          walkableRect: null,
          layers: valid.layers,
          // At (13000, 100) px: wider than the map.
          start: const MapPoint(
            x: 13000 / 256 + 100 / 128,
            y: 100 / 128 - 13000 / 256,
          ),
        );

        expect(check(far), [issue('inicio', 'is outside the map')]);
      });

      test('inside a collision of the file is reported', () {
        // The start is at (11.71875, 3.90625); the wall surrounds it.
        final blocked = staggered.copyWith(
          collisions: const [
            CollisionShape(
              points: [
                MapPoint(x: 11, y: 3),
                MapPoint(x: 12.5, y: 3),
                MapPoint(x: 12.5, y: 4.5),
                MapPoint(x: 11, y: 4.5),
              ],
            ),
          ],
        );

        expect(
          check(blocked),
          [issue('inicio', 'is inside a blocked zone')],
        );
      });

      test('with the base touching the edge of the zone is reported', () {
        // Just inside the zone, at (270, 1000) px: 14 px from its left side,
        // and the base of the test object is 0.25 tiles of radius.
        final edge = staggered.copyWith(
          start: const MapPoint(
            x: 270 / 256 + 1000 / 128,
            y: 1000 / 128 - 270 / 256,
          ),
        );

        expect(
          check(edge),
          [issue('inicio', 'is inside a blocked zone')],
        );
      });
    });
  });
}
