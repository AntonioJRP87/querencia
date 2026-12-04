import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:querencia/features/map/data/datasources/map_document_parser.dart';
import 'package:querencia/features/map/data/datasources/map_rules_source.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/services/map_validator.dart';

import 'fake_asset_bundle.dart';

/// The name of the map that has to say where the test object starts.
const testMapFile = 'mapa_prueba.tmx';

/// The name of the big test map, staggered, which has to say where the test
/// object starts and to have a walkable zone.
const bigMapFile = 'mapa_grande.tmx';

/// The rules of the map, read from the file of the game on the disk.
Future<MapRules> readMapRules() async {
  final text = File(MapRulesSource.assetPath).readAsStringSync();
  final result = await MapRulesSource(
    bundle: FakeAssetBundle({MapRulesSource.assetPath: text}),
  ).load();
  return result.getRight().toNullable()!;
}

/// Reads one map from the disk, as the game does.
MapDocument? readMapFile(File file) {
  final result = const MapDocumentParser().parse(
    fileName: p.basename(file.path),
    contents: file.readAsStringSync(),
    imageExists: (source) =>
        File(p.normalize(p.join(file.parent.path, source))).existsSync(),
  );
  return result.getRight().toNullable();
}

/// Checks every map (`*.tmx`) of [folder] with the same reader and the same
/// validator as the game, and returns one line per problem (file, layer and
/// reason), empty if all of them are valid.
Future<List<String>> checkMapFolder(Directory folder) async {
  final rules = await readMapRules();
  const parser = MapDocumentParser();
  const validator = MapValidator();

  final problems = <String>[];
  final maps =
      folder
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.tmx'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in maps) {
    final name = p.basename(file.path);
    parser
        .parse(
          fileName: name,
          contents: file.readAsStringSync(),
          imageExists: (source) =>
              File(p.normalize(p.join(file.parent.path, source))).existsSync(),
        )
        .match(
          (failure) => problems.add('$name: ${failure.message}'),
          (document) => problems.addAll(
            validator
                .validate(
                  document,
                  rules,
                  requireStart: name == testMapFile || name == bigMapFile,
                  requireWalkable: name == bigMapFile,
                )
                .map((issue) => issue.toString()),
          ),
        );
  }
  return problems;
}
