import 'dart:io';

import 'package:flutter/services.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';

import 'fake_asset_bundle.dart';
import 'map_files_check.dart';

/// A test map of the game (the test map by default), ready for the game and
/// with a bundle that serves its file and its images, read from the disk (a
/// flavored `flutter test` does not include `assets/tiles/`).
class MapWorldFixture {
  MapWorldFixture._(this.world, this.bundle, this.rules);

  /// Reads the map called [fileName] and its images from `assets/tiles/`.
  static Future<MapWorldFixture> load({String fileName = testMapFile}) async {
    final rules = await readMapRules();
    final file = File('assets/tiles/$fileName');
    final document = readMapFile(file)!;
    final binary = <String, ByteData>{};
    for (final image in Directory(
      'assets/tiles',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.png'))) {
      final name = image.path.split('/').last;
      binary['assets/tiles/$name'] = ByteData.sublistView(
        image.readAsBytesSync(),
      );
    }
    final bundle = FakeAssetBundle({
      'assets/tiles/$fileName': file.readAsStringSync(),
    }, binary: binary);
    final world = WorldMap(
      fileName: fileName,
      widthInTiles: document.widthInTiles,
      heightInTiles: document.heightInTiles,
      rules: rules,
      objects: document.objects,
      collisions: document.collisions,
      start: document.start,
      walkable: document.walkableAreaFor(rules),
      drawing: document.drawingFor(rules),
    );
    return MapWorldFixture._(world, bundle, rules);
  }

  /// The map, as the use case gives it.
  final WorldMap world;

  /// Serves the file of the map and its images.
  final FakeAssetBundle bundle;

  /// The rules of the map.
  final MapRules rules;
}
