import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/map/data/datasources/map_document_parser.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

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
}) =>
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<map version="1.10" orientation="$orientation" renderorder="right-down" '
    'width="$size" height="$size" tilewidth="$tileWidth" '
    'tileheight="$tileHeight" infinite="0">\n'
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

    test('a staggered or hexagonal map is another layout', () {
      expect(
        parse(tmx(orientation: 'staggered')).orientation,
        MapOrientation.other,
      );
      expect(
        parse(tmx(orientation: 'hexagonal')).orientation,
        MapOrientation.other,
      );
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
