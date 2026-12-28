import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/player/data/datasources/player_catalog_source.dart';

import '../../../support/fake_asset_bundle.dart';

/// The real art of the player (spec 010g, T9): the index that is in Git and,
/// when the atlases are in the folder, the files themselves. The atlases are
/// not committed (≈ 703 MB), so the strict check of
/// the files runs where they have been brought (`assets/player/PROVENANCE.md`) and is skipped in the CI.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const folder = 'assets/player';
  final catalog =
      jsonDecode(File(PlayerCatalogSource.catalogPath).readAsStringSync())
          as Map<String, Object?>;
  final index =
      jsonDecode(File(PlayerCatalogSource.indexPath).readAsStringSync())
          as Map<String, Object?>;
  final models = (index['models']! as Map<String, Object?>)
      .cast<String, Map<String, Object?>>();
  final atlasesAreThere = File('$folder/player-body-s1.json').existsSync();

  List<String> expectedModels() {
    List<String> names(String key) => (catalog[key]! as List).cast<String>();
    return [
      for (final s in names('silhouettes')) ...[
        'player-body-$s',
        'player-features-$s',
        for (final o in names('outfits')) 'player-outfit-$o-$s',
        for (final h in names('hairstyles')) 'player-hair-$h-$s',
      ],
      for (final t in names('tools')) 'player-tool-$t',
    ];
  }

  test(
    'the catalog is valid against the real index: RF-3, strict, no pilot mode',
    () async {
      final bundle = FakeAssetBundle({
        PlayerCatalogSource.catalogPath: File(
          PlayerCatalogSource.catalogPath,
        ).readAsStringSync(),
        PlayerCatalogSource.indexPath: File(
          PlayerCatalogSource.indexPath,
        ).readAsStringSync(),
      });

      final result = await PlayerCatalogSource(bundle: bundle).load();

      expect(
        result.isRight(),
        isTrue,
        reason: result.match((failure) => '$failure', (_) => ''),
      );
    },
  );

  test('the index has the 52 layers of the catalog and nothing else', () {
    final expected = expectedModels();
    expect(expected, hasLength(52));
    expect(models.keys.toList()..sort(), equals(expected..sort()));
  });

  test('every animation of the index has its 8 directions with frames', () {
    const directions = ['s', 'sw', 'w', 'nw', 'n', 'ne', 'e', 'se'];
    for (final entry in models.entries) {
      expect(entry.value, isNotEmpty, reason: entry.key);
      for (final clip in entry.value.entries) {
        final byDirection = (clip.value! as Map<String, Object?>)
            .cast<String, int>();
        expect(
          byDirection.keys.toList()..sort(),
          equals([...directions]..sort()),
          reason: '${entry.key}.${clip.key}',
        );
        expect(byDirection.values.every((n) => n > 0), isTrue);
      }
    }
  });

  test(
    'every layer has its JSON and atlases in the folder, as the index says',
    () {
      for (final entry in models.entries) {
        final file = File('$folder/${entry.key}.json');
        expect(file.existsSync(), isTrue, reason: '${entry.key}.json');
        final json =
            jsonDecode(file.readAsStringSync()) as Map<String, Object?>;

        final passes = json['passes']! as Map<String, Object?>;
        for (final pass in passes.values) {
          final atlases = ((pass! as Map<String, Object?>)['atlases']! as List)
              .cast<Map<String, Object?>>();
          expect(atlases, isNotEmpty, reason: entry.key);
          for (final atlas in atlases) {
            final name = atlas['file']! as String;
            expect(name, endsWith('.webp'));
            expect(
              File('$folder/$name').existsSync(),
              isTrue,
              reason: '${entry.key}: $name',
            );
          }
        }

        final animations = (json['animations']! as List)
            .cast<Map<String, Object?>>();
        expect(
          animations.map((a) => a['name']).toSet(),
          equals(entry.value.keys.toSet()),
          reason: entry.key,
        );
        for (final animation in animations) {
          final byDirection = (animation['directions']! as Map<String, Object?>)
              .cast<String, List<Object?>>();
          final expected =
              (entry.value[animation['name']]! as Map<String, Object?>)
                  .cast<String, int>();
          for (final direction in expected.entries) {
            expect(
              byDirection[direction.key]?.length,
              direction.value,
              reason: '${entry.key} ${animation['name']} ${direction.key}',
            );
          }
        }
      }
    },
    skip: atlasesAreThere
        ? false
        : 'the atlases are not committed (see assets/player/PROVENANCE.md)',
  );
}
