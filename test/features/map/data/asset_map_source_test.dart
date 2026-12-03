import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/data/datasources/asset_map_source.dart';

import '../../../support/fake_asset_bundle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const map = '<map/>';

  FakeAssetBundle bundleOf({
    Map<String, String> texts = const {'assets/tiles/mapa_prueba.tmx': map},
    List<String> assets = const [
      'assets/tiles/mapa_prueba.tmx',
      'assets/tiles/suelo.png',
      'assets/tiles/casa.png',
      'assets/images/comun.png',
    ],
  }) => FakeAssetBundle.withManifest(texts, assets);

  test('reads the text of the map from the folder of the maps', () async {
    final bundle = bundleOf();

    final files = await AssetMapSource(bundle: bundle).read('mapa_prueba.tmx');

    expect(files.contents, map);
    expect(bundle.requested, contains('assets/tiles/mapa_prueba.tmx'));
  });

  group('whether an image exists', () {
    Future<bool Function(String)> existsOf() async => (await AssetMapSource(
      bundle: bundleOf(),
    ).read('mapa_prueba.tmx')).imageExists;

    test('one next to the map does', () async {
      final exists = await existsOf();

      expect(exists('suelo.png'), isTrue);
      expect(exists('casa.png'), isTrue);
    });

    test('one that is not in the app does not', () async {
      final exists = await existsOf();

      expect(exists('arbol.png'), isFalse);
    });

    test(
      'a path is read from the folder of the map, as Tiled writes it',
      () async {
        final exists = await existsOf();

        expect(exists('../images/comun.png'), isTrue);
        expect(exists('./suelo.png'), isTrue);
        expect(exists('../images/otra.png'), isFalse);
      },
    );

    test('the image is not loaded to know it: only the list is read', () async {
      final bundle = bundleOf();

      final files = await AssetMapSource(
        bundle: bundle,
      ).read('mapa_prueba.tmx');
      files.imageExists('suelo.png');

      expect(bundle.requested, isNot(contains('assets/tiles/suelo.png')));
    });
  });

  group('what cannot be read', () {
    test('a map that is not in the app throws', () async {
      final source = AssetMapSource(bundle: bundleOf(texts: const {}));

      expect(() => source.read('mapa_prueba.tmx'), throwsA(anything));
    });

    test('an app with no list of assets throws', () async {
      final source = AssetMapSource(
        bundle: FakeAssetBundle({'assets/tiles/mapa_prueba.tmx': map}),
      );

      expect(() => source.read('mapa_prueba.tmx'), throwsA(anything));
    });
  });
}
