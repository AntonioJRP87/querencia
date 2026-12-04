import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/map/data/datasources/map_document_parser.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';

/// A map made in Tiled, as text, with the tile of the file at 256 × 128.
///
/// Positions are in pixels of the file; the house stands at (512, 640), that
/// is, at (4, 5) tiles.
const _tilesets = '''
 <tileset firstgid="1" name="suelo" tilewidth="256" tileheight="128" tilecount="1" columns="1">
  <image source="suelo.png" width="256" height="128"/>
 </tileset>
 <tileset firstgid="2" name="objetos" tilewidth="256" tileheight="384" tilecount="2" columns="0">
  <grid orientation="orthogonal" width="1" height="1"/>
  <tile id="0"><image source="casa.png" width="256" height="384"/></tile>
  <tile id="1"><image source="arbol.png" width="256" height="320"/></tile>
 </tileset>''';

const _objects = '''
 <objectgroup id="2" name="objetos">
  <object id="1" name="casa" gid="2" x="512" y="640" width="256" height="384"/>
  <object id="2" name="arbol" gid="3" x="1024" y="384" width="256" height="320"/>
  <object id="3" name="inicio" x="256" y="256"><point/></object>
 </objectgroup>''';

const _collisions = '''
 <objectgroup id="3" name="colisiones">
  <object id="4" x="512" y="512" width="256" height="256"/>
  <object id="5" x="1024" y="1024"><polygon points="0,0 256,0 128,200"/></object>
 </objectgroup>''';

String _ground({int size = 12}) =>
    ' <layer id="1" name="suelo" width="$size" height="$size">\n'
    '  <data encoding="csv">${List.filled(size * size, 1).join(',')}</data>\n'
    ' </layer>';

String tmx({
  String orientation = 'isometric',
  int tileWidth = 256,
  int tileHeight = 128,
  int size = 12,
  String? tilesets,
  String? layers,
  String attributes = '',
}) =>
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<map version="1.10" orientation="$orientation" renderorder="right-down" '
    'width="$size" height="$size" tilewidth="$tileWidth" '
    'tileheight="$tileHeight" infinite="0" $attributes>\n'
    '${tilesets ?? _tilesets}\n'
    '${layers ?? '${_ground(size: size)}\n$_objects\n$_collisions'}\n'
    '</map>';

void main() {
  const parser = MapDocumentParser();

  MapDocument parse(
    String text, {
    bool Function(String)? exists,
    String fileName = 'mapa_prueba.tmx',
  }) {
    final result = parser.parse(
      fileName: fileName,
      contents: text,
      imageExists: exists ?? (_) => true,
    );
    return result.getRight().toNullable()!;
  }

  DesignDataFailure failure(String text, {bool Function(String)? exists}) {
    final result = parser.parse(
      fileName: 'mapa_prueba.tmx',
      contents: text,
      imageExists: exists ?? (_) => true,
    );
    return result.getLeft().toNullable()! as DesignDataFailure;
  }

  group('a valid map', () {
    test('keeps the name of the file and its size', () {
      final document = parse(tmx());

      expect(document.fileName, 'mapa_prueba.tmx');
      expect(document.widthInTiles, 12);
      expect(document.heightInTiles, 12);
      expect(document.orientation, MapOrientation.isometric);
      expect(document.tileWidth, 256);
      expect(document.tileHeight, 128);
    });

    test('lists its layers with their kind, in order', () {
      expect(parse(tmx()).layers, const [
        MapLayerInfo(name: 'suelo', kind: MapLayerKind.tiles),
        MapLayerInfo(name: 'objetos', kind: MapLayerKind.objects),
        MapLayerInfo(name: 'colisiones', kind: MapLayerKind.objects),
      ]);
    });

    test('has no missing image when every image exists', () {
      expect(parse(tmx()).missingImages, isEmpty);
    });

    test('has a size that is not a square', () {
      final text = tmx().replaceFirst(
        'width="12" height="12" tilewidth',
        'width="20" height="7" tilewidth',
      );

      final document = parse(text);

      expect(document.widthInTiles, 20);
      expect(document.heightInTiles, 7);
    });
  });

  group('the objects', () {
    test('become objects with their base in tiles, in order', () {
      final objects = parse(tmx()).objects;

      expect(objects, hasLength(2));
      expect(objects[0].id, 1);
      expect(objects[0].name, 'casa');
      expect(objects[0].graphicId, 2);
      expect(objects[0].base, const MapPoint(x: 4, y: 5));
      expect(objects[0].order, 0);
      expect(objects[1].name, 'arbol');
      expect(objects[1].graphicId, 3);
      expect(objects[1].base, const MapPoint(x: 8, y: 3));
      expect(objects[1].order, 1);
    });

    test('are converted with the height of the tile of the file', () {
      // The same pixels with a tile of 128 × 64 are twice as many tiles.
      final text = tmx(tileWidth: 128, tileHeight: 64);

      final objects = parse(text).objects;

      expect(objects[0].base, const MapPoint(x: 8, y: 10));
    });

    test('moving an object in the file moves its base (RF-4)', () {
      final moved = tmx().replaceFirst('x="512" y="640"', 'x="768" y="896"');

      expect(parse(moved).objects.first.base, const MapPoint(x: 6, y: 7));
    });

    test('adding an object in the file adds it to the map (RF-4)', () {
      final more = tmx().replaceFirst(
        '<object id="3" name="inicio"',
        '<object id="9" name="pozo" gid="3" x="128" y="128" width="256" '
            'height="320"/>\n  <object id="3" name="inicio"',
      );

      final objects = parse(more).objects;

      expect(objects.map((o) => o.name), ['casa', 'arbol', 'pozo']);
      expect(objects.last.order, 2);
    });

    test('the flips of the tile are not part of the graphic', () {
      // The flag of a horizontal flip is the highest bit of the number.
      final flipped = tmx().replaceFirst(
        'name="casa" gid="2"',
        'name="casa" gid="${0x80000000 + 2}"',
      );

      expect(parse(flipped).objects.first.graphicId, 2);
    });

    test('one that has no image has no graphic', () {
      final text = tmx().replaceFirst(
        '<object id="2" name="arbol" gid="3" x="1024" y="384" width="256" height="320"/>',
        '<object id="2" name="arbol" x="1024" y="384" width="64" height="64"/>',
      );

      expect(parse(text).objects.last.graphicId, isNull);
    });

    test('an object with no name keeps an empty one', () {
      final text = tmx().replaceFirst('name="casa" ', '');

      expect(parse(text).objects.first.name, '');
    });

    test('an object called inicio that is not a point stays an object', () {
      final text = tmx().replaceFirst(
        '<object id="3" name="inicio" x="256" y="256"><point/></object>',
        '<object id="3" name="inicio" gid="3" x="256" y="256" '
            'width="256" height="320"/>',
      );

      final document = parse(text);

      expect(document.start, isNull);
      expect(document.objects.last.name, 'inicio');
      expect(document.objects.last.graphicId, 3);
    });

    test('a point that is not called inicio is an object with no graphic', () {
      final text = tmx().replaceFirst('name="inicio"', 'name="otro"');

      final document = parse(text);

      expect(document.start, isNull);
      expect(document.objects.last.name, 'otro');
      expect(document.objects.last.graphicId, isNull);
    });
  });

  group('the footprints of the objects', () {
    // The house stands at (512, 640) and the tree at (1024, 384): (4, 5) and
    // (8, 3) tiles. A shape of the collisions is the footprint of the object
    // with its name that has its base at the same point.
    String withShapes(String shapes) => tmx(
      layers:
          '${_ground()}\n$_objects\n'
          ' <objectgroup id="3" name="colisiones">\n$shapes\n </objectgroup>',
    );

    const house =
        '<object id="4" name="casa" x="512" y="640">\n'
        '<polygon points="0,0 256,0 256,128 0,128"/></object>';
    const tree =
        '<object id="5" name="arbol" x="1024" y="384">\n'
        '<polygon points="0,0 128,0 128,128"/></object>';

    test('is the shape of the collisions with its name and its base', () {
      final document = parse(withShapes('$house\n$tree'));

      expect(
        document.objects[0].footprint,
        const CollisionShape(
          points: [
            MapPoint(x: 4, y: 5),
            MapPoint(x: 6, y: 5),
            MapPoint(x: 6, y: 6),
            MapPoint(x: 4, y: 6),
          ],
        ),
      );
      expect(document.objects[1].footprint, document.collisions[1]);
    });

    test('is null for an object that has no shape (and for the start)', () {
      final document = parse(withShapes(house));

      expect(document.objects[0].footprint, isNotNull);
      expect(document.objects[1].footprint, isNull);
    });

    test('is null when there are no collisions at all', () {
      final document = parse(
        tmx(layers: '${_ground()}\n$_objects'),
      );

      expect(document.objects.map((o) => o.footprint), everyElement(isNull));
    });

    test('is null if the shape has another name', () {
      final document = parse(
        withShapes(house.replaceFirst('name="casa"', 'name="arbol"')),
      );

      expect(document.objects[0].footprint, isNull);
    });

    test('is null if the shape has no name', () {
      final document = parse(
        withShapes(house.replaceFirst(' name="casa"', '')),
      );

      expect(document.objects[0].footprint, isNull);
    });

    test('is null if the shape has the name but is somewhere else', () {
      final document = parse(
        withShapes(house.replaceFirst('x="512"', 'x="640"')),
      );

      expect(document.objects[0].footprint, isNull);
    });

    test('goes to each object with the same name, by its own base', () {
      const objects = '''
 <objectgroup id="2" name="objetos">
  <object id="1" name="arbol" gid="3" x="512" y="640" width="256" height="320"/>
  <object id="2" name="arbol" gid="3" x="1024" y="384" width="256" height="320"/>
 </objectgroup>''';
      final document = parse(
        tmx(
          layers:
              '${_ground()}\n$objects\n'
              ' <objectgroup id="3" name="colisiones">\n'
              '${tree.replaceFirst('id="5"', 'id="6"')}\n'
              '<object id="7" name="arbol" x="512" y="640">\n'
              '<polygon points="0,0 64,0 64,64"/></object>\n'
              ' </objectgroup>',
        ),
      );

      expect(document.objects[0].footprint, document.collisions[1]);
      expect(document.objects[1].footprint, document.collisions[0]);
    });

    test('the zones that block are still all the shapes of the layer', () {
      final document = parse(withShapes('$house\n$tree'));

      expect(document.collisions, hasLength(2));
    });

    test('are matched in tiles on a staggered map', () {
      final document = parse(
        tmx(
          orientation: 'staggered',
          attributes: 'staggeraxis="y" staggerindex="odd"',
          layers:
              '${_ground()}\n$_objects\n'
              ' <objectgroup id="3" name="colisiones">\n$house\n </objectgroup>',
        ),
      );

      expect(document.objects[0].footprint, document.collisions[0]);
      expect(document.objects[1].footprint, isNull);
    });

    test('are matched by the base that the alignment gives on a staggered '
        'map', () {
      // Aligned at the bottom left, the base is at the middle of the width:
      // 512 + 256 / 2 = 640.
      final document = parse(
        tmx(
          orientation: 'staggered',
          attributes: 'staggeraxis="y" staggerindex="odd"',
          tilesets: _tilesets.replaceFirst(
            'name="objetos"',
            'name="objetos" objectalignment="bottomleft"',
          ),
          layers:
              '${_ground()}\n$_objects\n'
              ' <objectgroup id="3" name="colisiones">\n'
              '${house.replaceFirst('x="512"', 'x="640"')}\n'
              ' </objectgroup>',
        ),
      );

      expect(document.objects[0].footprint, document.collisions[0]);
    });
  });

  group('the start', () {
    test('is the point called inicio, in tiles, and is not an object', () {
      final document = parse(tmx());

      expect(document.start, const MapPoint(x: 2, y: 2));
      expect(document.objects.map((o) => o.name), isNot(contains('inicio')));
    });

    test('is null when the map has none', () {
      final text = tmx().replaceFirst(
        '  <object id="3" name="inicio" x="256" y="256"><point/></object>\n',
        '',
      );

      expect(parse(text).start, isNull);
    });
  });

  group('the blocked zones', () {
    test('a rectangle has its four corners in tiles, in order', () {
      final first = parse(tmx()).collisions.first;

      expect(first.points, const [
        MapPoint(x: 4, y: 4),
        MapPoint(x: 6, y: 4),
        MapPoint(x: 6, y: 6),
        MapPoint(x: 4, y: 6),
      ]);
    });

    test(
      'a polygon has its points in tiles from the position of the object',
      () {
        final second = parse(tmx()).collisions[1];

        expect(second.points, const [
          MapPoint(x: 8, y: 8),
          MapPoint(x: 10, y: 8),
          MapPoint(x: 9, y: 9.5625),
        ]);
      },
    );

    test('there are as many as objects in the layer of collisions', () {
      expect(parse(tmx()).collisions, hasLength(2));
    });

    test('an empty layer of collisions gives none', () {
      final text = tmx(
        layers:
            '${_ground()}\n$_objects\n'
            ' <objectgroup id="3" name="colisiones"/>',
      );

      expect(parse(text).collisions, isEmpty);
    });

    test('an ellipse or an open line is a shape with no points, which the '
        'validator reports', () {
      final text = tmx(
        layers:
            '${_ground()}\n$_objects\n'
            ' <objectgroup id="3" name="colisiones">\n'
            '  <object id="4" x="512" y="512" width="256" height="256"><ellipse/></object>\n'
            '  <object id="5" x="0" y="0"><polyline points="0,0 256,256"/></object>\n'
            ' </objectgroup>',
      );

      expect(parse(text).collisions, const [
        CollisionShape(points: []),
        CollisionShape(points: []),
      ]);
    });

    test('the objects of another layer are not blocked zones', () {
      final text = tmx(
        layers:
            '${_ground()}\n$_objects\n$_collisions\n'
            ' <objectgroup id="9" name="decoracion">\n'
            '  <object id="8" x="0" y="0" width="128" height="128"/>\n'
            ' </objectgroup>',
      );

      expect(parse(text).collisions, hasLength(2));
      expect(parse(text).objects, hasLength(2));
    });
  });

  group('the layers that are missing or odd', () {
    test('a map with no layer of collisions has no blocked zones', () {
      final text = tmx(layers: '${_ground()}\n$_objects');

      final document = parse(text);

      expect(document.collisions, isEmpty);
      expect(document.layerNamed('colisiones'), isNull);
    });

    test('a map with no layer of objects has no objects and no start', () {
      final text = tmx(layers: '${_ground()}\n$_collisions');

      final document = parse(text);

      expect(document.objects, isEmpty);
      expect(document.start, isNull);
    });

    test('a layer of images and a group count as another kind', () {
      final text = tmx(
        layers:
            '${_ground()}\n$_objects\n$_collisions\n'
            ' <imagelayer id="7" name="fondo"><image source="fondo.png" width="10" height="10"/></imagelayer>\n'
            ' <group id="8" name="grupo"></group>',
      );

      final layers = parse(text).layers;

      expect(
        layers[3],
        const MapLayerInfo(name: 'fondo', kind: MapLayerKind.other),
      );
      expect(
        layers[4],
        const MapLayerInfo(name: 'grupo', kind: MapLayerKind.other),
      );
    });
  });

  group('the orientation', () {
    test('an orthogonal map', () {
      expect(
        parse(tmx(orientation: 'orthogonal')).orientation,
        MapOrientation.orthogonal,
      );
    });

    test('a staggered map', () {
      expect(
        parse(tmx(orientation: 'staggered')).orientation,
        MapOrientation.staggered,
      );
    });

    test('a hexagonal map is another layout', () {
      expect(
        parse(tmx(orientation: 'hexagonal')).orientation,
        MapOrientation.other,
      );
    });
  });

  group('a staggered map', () {
    // The same map as the isometric one, with the positions of Tiled in
    // pixels of the screen: at (x, y) pixels it is at x / 256 + y / 128 in x
    // and y / 128 - x / 256 in y, in tiles.
    const attributes = 'staggeraxis="y" staggerindex="odd"';
    const limits = '''
 <objectgroup id="4" name="limites">
  <object id="9" name="transitable" x="256" y="256" width="768" height="512"/>
 </objectgroup>''';

    String staggered({
      String? alignment,
      String extraLayers = '',
      String attrs = attributes,
    }) => tmx(
      orientation: 'staggered',
      attributes: attrs,
      tilesets: alignment == null
          ? null
          : _tilesets.replaceFirst(
              'name="objetos"',
              'name="objetos" objectalignment="$alignment"',
            ),
      layers: '${_ground()}\n$_objects\n$_collisions\n$extraLayers',
    );

    Matcher near(MapPoint p) => predicate<MapPoint>(
      (v) => (v.x - p.x).abs() < 1e-9 && (v.y - p.y).abs() < 1e-9,
      'is near (${p.x}, ${p.y})',
    );

    test('says along which axis it is staggered', () {
      expect(parse(staggered()).staggerAxis, MapStaggerAxis.rows);
      expect(
        parse(
          staggered(attrs: 'staggeraxis="x" staggerindex="odd"'),
        ).staggerAxis,
        MapStaggerAxis.columns,
      );
      expect(parse(staggered(attrs: '')).staggerAxis, isNull);
    });

    test('an isometric map has no axis', () {
      expect(parse(tmx()).staggerAxis, isNull);
    });

    test('converts the objects from pixels of the screen to tiles', () {
      final document = parse(staggered());

      expect(document.objects[0].base, near(const MapPoint(x: 7, y: 3)));
      expect(
        document.objects[1].base,
        near(
          const MapPoint(x: 1024 / 256 + 384 / 128, y: 384 / 128 - 1024 / 256),
        ),
      );
    });

    test('converts the start', () {
      expect(parse(staggered()).start, near(const MapPoint(x: 3, y: 1)));
    });

    test('converts a rectangle into the four corners it has on the map', () {
      final points = parse(staggered()).collisions.first.points;

      expect(points, hasLength(4));
      expect(points[0], near(const MapPoint(x: 6, y: 2)));
      expect(points[1], near(const MapPoint(x: 7, y: 1)));
      expect(points[2], near(const MapPoint(x: 9, y: 3)));
      expect(points[3], near(const MapPoint(x: 8, y: 4)));
    });

    test('converts a polygon point by point', () {
      final points = parse(staggered()).collisions[1].points;

      expect(points, hasLength(3));
      expect(points[0], near(const MapPoint(x: 12, y: 4)));
      expect(points[1], near(const MapPoint(x: 13, y: 3)));
      expect(points[2], near(const MapPoint(x: 14.0625, y: 5.0625)));
    });

    test('puts an object that Tiled aligns at the bottom where it says', () {
      for (final alignment in [null, 'bottom']) {
        final document = parse(staggered(alignment: alignment));

        expect(
          document.objects.first.base,
          near(const MapPoint(x: 7, y: 3)),
          reason: '$alignment',
        );
        expect(document.badAlignments, isEmpty, reason: '$alignment');
      }
    });

    test('puts an object aligned at the bottom left at the middle of its '
        'width', () {
      final document = parse(staggered(alignment: 'bottomleft'));

      // The house is 256 px wide: its base is 128 px to the right of the
      // position (512, 640).
      expect(document.objects.first.base, near(const MapPoint(x: 7.5, y: 2.5)));
      expect(document.badAlignments, isEmpty);
    });

    test('lists a tileset whose objects have an alignment that it does not '
        'know how to place', () {
      final document = parse(staggered(alignment: 'center'));

      expect(document.badAlignments, ['objetos']);
    });

    test('does not list a tileset that no object uses', () {
      final text = tmx(
        orientation: 'staggered',
        attributes: attributes,
        tilesets: _tilesets.replaceFirst(
          'name="suelo"',
          'name="suelo" objectalignment="center"',
        ),
      );

      expect(parse(text).badAlignments, isEmpty);
    });

    test('an isometric map does not look at the alignment', () {
      final text = tmx(
        tilesets: _tilesets.replaceFirst(
          'name="objetos"',
          'name="objetos" objectalignment="center"',
        ),
      );
      final document = parse(text);

      expect(document.badAlignments, isEmpty);
      expect(document.objects.first.base, const MapPoint(x: 4, y: 5));
    });

    test('reads the walkable zone in pixels of the file', () {
      final document = parse(staggered(extraLayers: limits));

      expect(
        document.walkableRect,
        const ScreenRect(left: 256, top: 256, right: 1024, bottom: 768),
      );
      expect(document.layerNamed('limites')!.kind, MapLayerKind.objects);
    });

    test('without the layer of limits there is no walkable zone', () {
      expect(parse(staggered()).walkableRect, isNull);
    });

    test('a layer of limits without the rectangle has no zone either', () {
      final text = staggered(
        extraLayers: limits.replaceFirst('transitable', 'otra'),
      );

      expect(parse(text).walkableRect, isNull);
    });

    test('a zone that is not a rectangle is not a zone', () {
      final text = staggered(
        extraLayers: limits.replaceFirst(
          'width="768" height="512"/>',
          '><polygon points="0,0 100,0 50,50"/></object>',
        ),
      );

      expect(parse(text).walkableRect, isNull);
    });
  });

  group('the images', () {
    test('one that is missing is listed', () {
      final document = parse(tmx(), exists: (path) => path != 'casa.png');

      expect(document.missingImages, ['casa.png']);
    });

    test('every missing image is listed once, in order', () {
      final document = parse(tmx(), exists: (_) => false);

      expect(document.missingImages, ['suelo.png', 'casa.png', 'arbol.png']);
    });

    test('the paths are asked as they are written in the file', () {
      final asked = <String>[];

      parse(
        tmx(),
        exists: (path) {
          asked.add(path);
          return true;
        },
      );

      expect(asked, ['suelo.png', 'casa.png', 'arbol.png']);
    });

    test('an image used by two tiles is asked and listed once', () {
      final text = tmx(
        tilesets:
            ' <tileset firstgid="1" name="a" tilewidth="256" '
            'tileheight="128" tilecount="1" columns="1">\n'
            '  <image source="suelo.png" width="256" height="128"/>\n'
            ' </tileset>\n'
            ' <tileset firstgid="2" name="b" tilewidth="256" '
            'tileheight="128" tilecount="1" columns="1">\n'
            '  <image source="suelo.png" width="256" height="128"/>\n'
            ' </tileset>',
      );

      expect(parse(text, exists: (_) => false).missingImages, ['suelo.png']);
    });
  });

  group('a file that cannot be read', () {
    void expectUnreadable(DesignDataFailure failure) {
      expect(failure.issues, hasLength(1));
      expect(failure.issues.single.file, 'mapa_prueba.tmx');
      expect(failure.issues.single.path, '');
      expect(failure.issues.single.reason, startsWith('is not valid TMX'));
    }

    test('broken XML', () {
      expectUnreadable(failure('<map version="1.10" orientation="isometric"'));
    });

    test('an empty file', () {
      expectUnreadable(failure(''));
    });

    test('text that is not XML', () {
      expectUnreadable(failure('this is not a map'));
    });

    test('XML that is not a map', () {
      expectUnreadable(failure('<html><body>hello</body></html>'));
    });

    test('a map without its size', () {
      expectUnreadable(
        failure(
          tmx().replaceFirst('width="12" height="12" tilewidth', 'tilewidth'),
        ),
      );
    });

    test(
      'the failure is the one of design data, with the name of the file',
      () {
        final result = parser.parse(
          fileName: 'otro.tmx',
          contents: '',
          imageExists: (_) => true,
        );

        expect(result.getLeft().toNullable(), isA<DesignDataFailure>());
        expect(
          (result.getLeft().toNullable()! as DesignDataFailure)
              .issues
              .single
              .file,
          'otro.tmx',
        );
      },
    );
  });

  group('a tileset outside the map', () {
    test('is reported: it has to be embedded in the map', () {
      final text = tmx(
        tilesets:
            ' <tileset firstgid="1" source="suelo.tsx"/>\n'
            ' <tileset firstgid="2" name="objetos" tilewidth="256" '
            'tileheight="384" tilecount="1" columns="0">\n'
            '  <tile id="0"><image source="casa.png" width="256" height="384"/></tile>\n'
            ' </tileset>',
      );

      final result = failure(text);

      expect(result.issues, hasLength(1));
      expect(result.issues.single.file, 'mapa_prueba.tmx');
      expect(result.issues.single.path, 'tileset "suelo.tsx"');
      expect(result.issues.single.reason, contains('embed'));
    });

    test('every one is reported', () {
      final text = tmx(
        tilesets:
            ' <tileset firstgid="1" source="a.tsx"/>\n'
            ' <tileset firstgid="2" source="b.tsx"/>',
      );

      expect(failure(text).issues.map((i) => i.path), [
        'tileset "a.tsx"',
        'tileset "b.tsx"',
      ]);
    });
  });

  test('the result is a Right with the document when all goes well', () {
    final result = parser.parse(
      fileName: 'mapa_prueba.tmx',
      contents: tmx(),
      imageExists: (_) => true,
    );

    expect(result, isA<Right<Failure, MapDocument>>());
  });
}
