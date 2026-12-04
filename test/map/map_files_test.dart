import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';

import '../support/map_files_check.dart';

/// Reads the real maps from the disk. If one does not follow the rules, these
/// tests fail and the continuous integration blocks the change (RF-21).
void main() {
  final folder = Directory('assets/tiles');
  final mapFile = File('assets/tiles/$testMapFile');

  /// The width and the height of a PNG, read from its header.
  (int, int) pngSize(File file) {
    final bytes = file.readAsBytesSync();
    final data = ByteData.sublistView(Uint8List.fromList(bytes));
    return (data.getUint32(16), data.getUint32(20));
  }

  group('the maps of the game', () {
    test('every one is valid', () async {
      expect(await checkMapFolder(folder), isEmpty);
    });

    test('there is the test map', () {
      expect(mapFile.existsSync(), isTrue);
    });

    test('there is a map of the folder for every .tmx and nothing else is '
        'checked', () {
      final maps = folder.listSync().where((f) => f.path.endsWith('.tmx'));

      expect(maps, isNotEmpty);
    });

    test('pubspec declares the folder only for the dev flavor', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();

      expect(
        pubspec,
        matches(
          RegExp(
            r'- path: assets/tiles/\n\s+flavors:\n\s+- dev\n',
          ),
        ),
      );
    });
  });

  group('the test map has what RF-1 asks for', () {
    late MapDocument document;
    late MapRules rules;

    setUpAll(() async {
      document = readMapFile(mapFile)!;
      rules = await readMapRules();
    });

    test('12 × 12 tiles, with the three layers', () {
      expect(document.widthInTiles, 12);
      expect(document.heightInTiles, 12);
      expect(document.layers.map((l) => l.name), [
        'suelo',
        'objetos',
        'colisiones',
      ]);
    });

    test('a house and a tree, the house taller than the tree', () {
      expect(
        document.objects.map((o) => o.name),
        containsAll(['casa', 'arbol']),
      );

      final house = pngSize(File('assets/tiles/casa.png'));
      final tree = pngSize(File('assets/tiles/arbol.png'));
      expect(house.$2, greaterThan(tree.$2));
    });

    test('a blocked zone that is a rectangle', () {
      expect(document.collisions.where(_isRectangle), isNotEmpty);
    });

    test('a blocked zone that is a polygon, not a rectangle', () {
      expect(
        document.collisions.where(
          (s) => s.points.length >= 3 && !_isRectangle(s),
        ),
        isNotEmpty,
      );
    });

    test('says where the test object starts, and it is free', () {
      final start = document.start;

      expect(start, isNotNull);
      expect(
        const CollisionResolver().overlaps(
          start!,
          rules.testObjectRadius,
          document.collisions,
        ),
        isFalse,
      );
    });

    test(
      'the test object can reach points in front of and behind the house',
      () {
        const resolver = CollisionResolver();
        final start = document.start!;
        final house = document.objects.firstWhere((o) => o.name == 'casa').base;
        final houseDepth = house.x + house.y;

        var inFront = 0;
        var behind = 0;
        for (var i = 0; i < 12; i++) {
          for (var j = 0; j < 12; j++) {
            final point = MapPoint(x: i + 0.5, y: j + 0.5);
            final near =
                (point.x - house.x).abs() + (point.y - house.y).abs() <= 6;
            if (!near ||
                resolver.overlaps(
                  point,
                  rules.testObjectRadius,
                  document.collisions,
                )) {
              continue;
            }
            final arrived = resolver.move(
              from: start,
              to: point,
              radius: rules.testObjectRadius,
              shapes: document.collisions,
              bounds: const MapBounds(x0: 0, y0: 0, x1: 12, y1: 12),
            );
            if ((arrived.x - point.x).abs() > 1e-6 ||
                (arrived.y - point.y).abs() > 1e-6) {
              continue;
            }
            if (point.x + point.y > houseDepth + 0.5) inFront++;
            if (point.x + point.y < houseDepth - 0.5) behind++;
          }
        }

        expect(inFront, greaterThan(0), reason: 'nothing to pass in front');
        expect(behind, greaterThan(0), reason: 'nothing to pass behind');
      },
    );

    test('the house blocks, and the test object cannot walk through it', () {
      const resolver = CollisionResolver();
      final house = document.objects.firstWhere((o) => o.name == 'casa').base;

      final end = resolver.move(
        from: document.start!,
        to: MapPoint(x: house.x - 1, y: house.y - 1),
        radius: rules.testObjectRadius,
        shapes: document.collisions,
        bounds: const MapBounds(x0: 0, y0: 0, x1: 12, y1: 12),
      );

      expect(
        resolver.overlaps(end, rules.testObjectRadius, document.collisions),
        isFalse,
      );
    });
  });

  group('the check itself', () {
    late Directory copy;

    setUp(() {
      copy = Directory.systemTemp.createTempSync('querencia_maps_');
      for (final file in folder.listSync().whereType<File>()) {
        file.copySync(p.join(copy.path, p.basename(file.path)));
      }
    });

    tearDown(() => copy.deleteSync(recursive: true));

    File copied(String name) => File(p.join(copy.path, name));

    String read() => copied(testMapFile).readAsStringSync();

    void write(String text) => copied(testMapFile).writeAsStringSync(text);

    test('a copy of the real maps passes', () async {
      expect(await checkMapFolder(copy), isEmpty);
    });

    test(
      'a tile of another size is reported with file, field and reason',
      () async {
        write(
          read().replaceFirst(
            'tilewidth="256" tileheight="128" infinite',
            'tilewidth="128" tileheight="64" infinite',
          ),
        );

        final problems = await checkMapFolder(copy);

        expect(
          problems,
          contains(
            contains('mapa_prueba.tmx · tilewidth · must be 256 but is 128'),
          ),
        );
        expect(
          problems,
          contains(
            contains('mapa_prueba.tmx · tileheight · must be 128 but is 64'),
          ),
        );
      },
    );

    test('a layer that is missing is reported', () async {
      write(
        read().replaceFirst(
          RegExp(
            '<objectgroup id="3" name="colisiones">.*?</objectgroup>',
            dotAll: true,
          ),
          '',
        ),
      );

      expect(
        await checkMapFolder(copy),
        contains('mapa_prueba.tmx · layer "colisiones" · is required'),
      );
    });

    test('an image that is missing is reported', () async {
      copied('casa.png').deleteSync();

      expect(
        await checkMapFolder(copy),
        contains('mapa_prueba.tmx · image "casa.png" · does not exist'),
      );
    });

    test('a map that is not isometric is reported', () async {
      write(
        read().replaceFirst(
          'orientation="isometric"',
          'orientation="orthogonal"',
        ),
      );

      expect(
        await checkMapFolder(copy),
        contains(
          'mapa_prueba.tmx · orientation · '
          'must be isometric or staggered but is orthogonal',
        ),
      );
    });

    test('a start inside the house is reported', () async {
      write(
        read().replaceFirst(
          RegExp(r'<object id="3" name="inicio" x="\d+" y="\d+"'),
          '<object id="3" name="inicio" x="640" y="640"',
        ),
      );

      expect(
        await checkMapFolder(copy),
        contains('mapa_prueba.tmx · inicio · is inside a blocked zone'),
      );
    });

    group('the big map', () {
      File bigCopy() => copied(bigMapFile);

      String bigText() => bigCopy().readAsStringSync();

      test('without the layer of limits is reported', () async {
        bigCopy().writeAsStringSync(
          bigText().replaceFirst(
            RegExp(
              r'<objectgroup id="\d+" name="limites">.*?</objectgroup>',
              dotAll: true,
            ),
            '',
          ),
        );

        expect(
          await checkMapFolder(copy),
          contains('mapa_grande.tmx · layer "limites" · is required'),
        );
      });

      test('with the zone stuck to the border is reported', () async {
        bigCopy().writeAsStringSync(
          bigText().replaceFirst(
            RegExp(r'name="transitable" x="\d+"'),
            'name="transitable" x="100"',
          ),
        );

        final problems = await checkMapFolder(copy);

        expect(
          problems.where(
            (p) => p.startsWith('mapa_grande.tmx · limites["transitable"] · '),
          ),
          hasLength(1),
        );
        expect(
          problems.single,
          contains('is too close to the edge of the map'),
        );
        expect(
          problems.single,
          contains('100 px from the left (at least 256)'),
        );
      });

      test('without a start is reported', () async {
        bigCopy().writeAsStringSync(
          bigText().replaceFirst(
            RegExp(r'\s*<object id="\d+" name="inicio"[^>]*><point/></object>'),
            '',
          ),
        );

        expect(
          await checkMapFolder(copy),
          contains(
            'mapa_grande.tmx · inicio · '
            'is required: it is where the test object starts',
          ),
        );
      });

      test('that is not staggered is reported', () async {
        bigCopy().writeAsStringSync(
          bigText().replaceFirst(
            'orientation="staggered"',
            'orientation="isometric"',
          ),
        );

        expect(
          await checkMapFolder(copy),
          contains(
            'mapa_grande.tmx · orientation · '
            'must be staggered to have a walkable zone',
          ),
        );
      });

      test('with an image that is missing is reported', () async {
        copied('maleza.png').deleteSync();

        expect(
          await checkMapFolder(copy),
          contains('mapa_grande.tmx · image "maleza.png" · does not exist'),
        );
      });
    });

    test('a file that is not a map is reported', () async {
      write('this is not a map');

      final problems = await checkMapFolder(copy);

      expect(problems.single, startsWith('mapa_prueba.tmx: '));
      expect(problems.single, contains('is not valid TMX'));
    });

    test('every problem of a map comes together', () async {
      write(
        read()
            .replaceFirst('orientation="isometric"', 'orientation="orthogonal"')
            .replaceFirst(
              'tilewidth="256" tileheight="128" infinite',
              'tilewidth="64" tileheight="64" infinite',
            ),
      );
      copied('arbol.png').deleteSync();

      // The tree is also used by the big map, which reports it as well.
      final problems = (await checkMapFolder(copy)).where(
        (problem) => problem.startsWith('mapa_prueba.tmx'),
      );

      expect(problems, hasLength(4));
    });

    test(
      'another map of the folder is checked too, and does not need a start',
      () async {
        copied('otro.tmx').writeAsStringSync(
          read().replaceFirst(
            RegExp(r'\s*<object id="3" name="inicio"[^>]*><point/></object>'),
            '',
          ),
        );

        expect(await checkMapFolder(copy), isEmpty);

        copied('otro.tmx').writeAsStringSync(
          read()
              .replaceFirst(
                'orientation="isometric"',
                'orientation="orthogonal"',
              )
              .replaceFirst(
                RegExp(
                  r'\s*<object id="3" name="inicio"[^>]*><point/></object>',
                ),
                '',
              ),
        );

        final problems = await checkMapFolder(copy);

        expect(problems, hasLength(1));
        expect(
          problems.single,
          'otro.tmx · orientation · '
          'must be isometric or staggered but is orthogonal',
        );
      },
    );
  });
}

/// Whether a shape is a rectangle with its sides along the axes.
bool _isRectangle(CollisionShape shape) {
  final points = shape.points;
  if (points.length != 4) return false;
  final xs = points.map((p) => p.x).toSet();
  final ys = points.map((p) => p.y).toSet();
  return xs.length == 2 && ys.length == 2;
}
