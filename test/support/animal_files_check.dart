import 'dart:io';

import 'package:querencia/features/animal_art/data/datasources/animal_catalog_source.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';

import 'fake_asset_bundle.dart';

/// The catalog of the animals, read from the file of the game on the disk.
Future<AnimalCatalog> readAnimalCatalog() async {
  const path = 'assets/data/animal_art.json';
  final result = await AnimalCatalogSource(
    bundle: FakeAssetBundle({path: File(path).readAsStringSync()}),
  ).load();
  return result.getRight().toNullable()!;
}
