import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/player/data/datasources/player_catalog_source.dart';

import '../support/fake_asset_bundle.dart';

/// The sample of `player_art_index.json` is written by the export tool (its
/// pytest keeps the file equal to what the tool writes), and the game must
/// read it: the catalog and the index agree on every layer, animation,
/// direction and frame.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the index written by the export tool passes the reader', () async {
    final bundle = FakeAssetBundle({
      PlayerCatalogSource.catalogPath: File(
        PlayerCatalogSource.catalogPath,
      ).readAsStringSync(),
      PlayerCatalogSource.indexPath: File(
        'test/fixtures/player/player_art_index.json',
      ).readAsStringSync(),
    });

    final result = await PlayerCatalogSource(bundle: bundle).load();

    expect(result.isRight(), isTrue, reason: '${result.getLeft()}');
  });
}
