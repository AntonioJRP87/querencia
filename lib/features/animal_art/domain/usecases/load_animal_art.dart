import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_failure.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_set.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/animal_art/domain/repositories/animal_art_repository.dart';

/// What `LoadAnimalArt` needs: the ids of the animals to load (`dog`, `hen`).
class LoadAnimalArtParams extends Equatable {
  /// Creates the request to load the art of [animalIds].
  const LoadAnimalArtParams({required this.animalIds});

  /// The animals whose art is wanted.
  final List<String> animalIds;

  @override
  List<Object?> get props => [animalIds];
}

/// Loads the art of some animals: the rules, the JSON of each model and the
/// PNG of each of its atlases, and checks that they fit what the animal needs
/// (spec 008, RF-3, RF-20, RF-22).
///
/// The art has to be there and be right: the eight directions with the same
/// number of frames, every animation that the animal has in `animal_art.json`
/// and the frames per second of the rules. If not, the failure names the
/// model and what is wrong, and nothing is loaded: the game does not start
/// with half an animal.
class LoadAnimalArt implements UseCase<AnimalArtSet, LoadAnimalArtParams> {
  /// Creates the use case.
  const LoadAnimalArt({required this._repository});

  final AnimalArtRepository _repository;

  @override
  Future<Either<Failure, AnimalArtSet>> call(LoadAnimalArtParams params) async {
    final catalogResult = await _repository.loadCatalog();
    final catalog = catalogResult.toNullable();
    if (catalog == null) return left(catalogResult.getLeft().toNullable()!);

    final assets = <String, AnimalArtAsset>{};
    for (final id in params.animalIds) {
      final art = catalog.byId(id);
      if (art == null) {
        return left(
          AnimalArtFailure(
            AnimalArtProblem.notDeclared,
            id,
            'the animal is not in animal_art.json',
          ),
        );
      }
      final loaded = await _loadOne(catalog, art);
      final asset = loaded.toNullable();
      if (asset == null) return left(loaded.getLeft().toNullable()!);
      assets[id] = asset;
    }
    return right(AnimalArtSet(catalog: catalog, assets: assets));
  }

  Future<Either<Failure, AnimalArtAsset>> _loadOne(
    AnimalCatalog catalog,
    AnimalArt art,
  ) async {
    final sheetResult = await _repository.loadSheet(art.model);
    final sheet = sheetResult.toNullable();
    if (sheet == null) return left(sheetResult.getLeft().toNullable()!);

    final wrong = _check(catalog, art, sheet);
    if (wrong != null) return left(wrong);

    final atlasBytes = <String, Uint8List>{};
    for (final atlas in sheet.atlases) {
      final bytes = await _repository.loadAtlas(art.model, atlas.file);
      final data = bytes.toNullable();
      if (data == null) return left(bytes.getLeft().toNullable()!);
      atlasBytes[atlas.file] = data;
    }
    return right(
      AnimalArtAsset(art: art, sheet: sheet, atlasBytes: atlasBytes),
    );
  }

  AnimalArtFailure? _check(
    AnimalCatalog catalog,
    AnimalArt art,
    SpriteSheet sheet,
  ) {
    final model = art.model;
    if (sheet.model != model) {
      return AnimalArtFailure(
        AnimalArtProblem.invalidJson,
        model,
        'the JSON in its folder is of the model ${sheet.model}',
      );
    }
    if (sheet.fps != catalog.rules.fps) {
      return AnimalArtFailure(
        AnimalArtProblem.wrongFps,
        model,
        'the model has ${sheet.fps} frames per second and the rules '
        '${catalog.rules.fps}',
      );
    }
    final expected = AnimalFacing.values.map((f) => f.name).toSet();
    if (sheet.directions.toSet().difference(expected).isNotEmpty ||
        expected.difference(sheet.directions.toSet()).isNotEmpty) {
      return AnimalArtFailure(
        AnimalArtProblem.wrongDirections,
        model,
        'it must have the directions ${expected.join(', ')} and has '
        '${sheet.directions.join(', ')}',
      );
    }
    for (final name in art.animations.keys) {
      final animation = sheet.animations[name];
      if (animation == null || animation.frameCount == 0) {
        return AnimalArtFailure(
          AnimalArtProblem.missingAnimation,
          model,
          'the animation $name is not in the model',
        );
      }
      for (final direction in expected) {
        if ((animation.frames[direction] ?? const []).length !=
            animation.frameCount) {
          return AnimalArtFailure(
            AnimalArtProblem.wrongDirections,
            model,
            'the animation $name has a different number of frames in '
            'the direction $direction',
          );
        }
      }
    }
    return _checkFrames(model, sheet);
  }

  /// Every frame has to be in an atlas that the sheet declares and inside it.
  AnimalArtFailure? _checkFrames(String model, SpriteSheet sheet) {
    final atlases = {for (final atlas in sheet.atlases) atlas.name: atlas};
    for (final animation in sheet.animations.values) {
      for (final frames in animation.frames.values) {
        for (final frame in frames) {
          final atlas = atlases[frame.atlas];
          if (atlas == null) {
            return AnimalArtFailure(
              AnimalArtProblem.invalidJson,
              model,
              'the frame ${frame.name} is in the atlas ${frame.atlas}, which '
              'the model does not declare',
            );
          }
          final rect = frame.rect;
          if (rect.x < 0 ||
              rect.y < 0 ||
              rect.width <= 0 ||
              rect.height <= 0 ||
              rect.x + rect.width > atlas.width ||
              rect.y + rect.height > atlas.height) {
            return AnimalArtFailure(
              AnimalArtProblem.invalidJson,
              model,
              'the frame ${frame.name} is not inside its atlas ${atlas.name}',
            );
          }
        }
      }
    }
    return null;
  }
}
