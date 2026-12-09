import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';

/// Where the art of the animals comes from.
abstract interface class AnimalArtRepository {
  /// The rules of the animals and the animals that have art.
  Future<Either<Failure, AnimalCatalog>> loadCatalog();

  /// The JSON of the exported [model], already read.
  Future<Either<Failure, SpriteSheet>> loadSheet(String model);

  /// The PNG [file] of an atlas of the exported [model].
  Future<Either<Failure, Uint8List>> loadAtlas(String model, String file);
}
