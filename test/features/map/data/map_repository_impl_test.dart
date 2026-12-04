import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/map/data/datasources/asset_map_source.dart';
import 'package:querencia/features/map/data/datasources/map_document_parser.dart';
import 'package:querencia/features/map/data/datasources/map_rules_source.dart';
import 'package:querencia/features/map/data/repositories/map_repository_impl.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';

import '../../../support/fake_app_logger.dart';
import '../../../support/fake_asset_bundle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const rulesText =
      '{"tileWidth": 128, "tileHeight": 64, "renderScale": 2, '
      '"testObjectBaseTiles": 0.5, "cameraMarginTiles": 2, '
      '"cameraMarginVerticalTiles": 2}';

  const mapText =
      '<?xml version="1.0"?>\n'
      '<map version="1.10" orientation="isometric" width="4" height="4" '
      'tilewidth="256" tileheight="128">\n'
      ' <tileset firstgid="1" name="suelo" tilewidth="256" tileheight="128" '
      'tilecount="1" columns="1">\n'
      '  <image source="suelo.png" width="256" height="128"/>\n'
      ' </tileset>\n'
      ' <layer id="1" name="suelo" width="4" height="4">\n'
      '  <data encoding="csv">1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1</data>\n'
      ' </layer>\n'
      ' <objectgroup id="2" name="objetos"/>\n'
      ' <objectgroup id="3" name="colisiones"/>\n'
      '</map>';

  late FakeAppLogger logger;

  setUp(() => logger = FakeAppLogger());

  MapRepositoryImpl repositoryOn(FakeAssetBundle bundle) => MapRepositoryImpl(
    rulesSource: MapRulesSource(bundle: bundle),
    mapSource: AssetMapSource(bundle: bundle),
    parser: const MapDocumentParser(),
    logger: logger,
  );

  FakeAssetBundle bundle({
    String? map = mapText,
    List<String> assets = const [
      'assets/tiles/mapa_prueba.tmx',
      'assets/tiles/suelo.png',
    ],
  }) => FakeAssetBundle.withManifest({
    'assets/data/map_rules.json': rulesText,
    'assets/tiles/mapa_prueba.tmx': ?map,
  }, assets);

  group('loadRules', () {
    test('reads the rules of the map', () async {
      final result = await repositoryOn(bundle()).loadRules();

      expect(
        result.getRight().toNullable(),
        const MapRules(
          tileWidth: 128,
          tileHeight: 64,
          renderScale: 2,
          testObjectBaseTiles: 0.5,
          cameraMarginTiles: 2,
          cameraMarginVerticalTiles: 2,
        ),
      );
    });

    test('rules that are wrong are issues of their file', () async {
      final wrong = FakeAssetBundle.withManifest({
        'assets/data/map_rules.json': '{}',
      }, const []);

      final failure =
          (await repositoryOn(wrong).loadRules()).getLeft().toNullable()!
              as DesignDataFailure;

      expect(failure.issues, hasLength(6));
      expect(failure.issues.first.file, 'map_rules.json');
    });
  });

  group('loadDocument', () {
    test('reads and understands the map', () async {
      final result = await repositoryOn(
        bundle(),
      ).loadDocument('mapa_prueba.tmx');

      final document = result.getRight().toNullable()!;
      expect(document.fileName, 'mapa_prueba.tmx');
      expect(document.widthInTiles, 4);
      expect(document.orientation, MapOrientation.isometric);
      expect(document.missingImages, isEmpty);
      expect(logger.calls, isEmpty);
    });

    test('an image that the app does not have is a missing image', () async {
      final result = await repositoryOn(
        bundle(assets: const ['assets/tiles/mapa_prueba.tmx']),
      ).loadDocument('mapa_prueba.tmx');

      expect(result.getRight().toNullable()!.missingImages, ['suelo.png']);
    });

    test('a map that is not in the app is an issue of that file', () async {
      final result = await repositoryOn(
        bundle(map: null),
      ).loadDocument('mapa_prueba.tmx');

      final failure = result.getLeft().toNullable()! as DesignDataFailure;
      expect(failure.issues, hasLength(1));
      expect(failure.issues.single.file, 'mapa_prueba.tmx');
      expect(failure.issues.single.path, '');
      expect(failure.issues.single.reason, startsWith('cannot be read'));
    });

    test('a map that is not valid TMX is an issue of that file', () async {
      final result = await repositoryOn(
        bundle(map: '<map'),
      ).loadDocument('mapa_prueba.tmx');

      final failure = result.getLeft().toNullable()! as DesignDataFailure;
      expect(failure.issues.single.reason, startsWith('is not valid TMX'));
    });

    test(
      'an app with no list of assets cannot say which images exist',
      () async {
        final noManifest = FakeAssetBundle({
          'assets/data/map_rules.json': rulesText,
          'assets/tiles/mapa_prueba.tmx': mapText,
        });

        final result = await repositoryOn(
          noManifest,
        ).loadDocument('mapa_prueba.tmx');

        final failure = result.getLeft().toNullable()! as DesignDataFailure;
        expect(failure.issues.single.reason, startsWith('cannot be read'));
      },
    );

    test('the file name is the one that was asked for', () async {
      final result = await repositoryOn(
        bundle(map: null),
      ).loadDocument('otro.tmx');

      final failure = result.getLeft().toNullable()! as DesignDataFailure;
      expect(failure.issues.single.file, 'otro.tmx');
    });
  });
}
