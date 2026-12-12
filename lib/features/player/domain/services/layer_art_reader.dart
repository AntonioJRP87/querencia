import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/entities/player_look_art.dart';
import 'package:querencia/features/player/domain/repositories/player_repository.dart';

/// A clip of the player: an animation in one direction.
typedef PlayerClip = (PlayerAnimation, AnimalFacing);

/// Reads the art of one layer for some clips: its sheet (unless it is
/// already known), a check that the sheet has those clips as the catalog
/// says, and the PNG of the atlases they use, each read once.
///
/// Anything wrong is a [PlayerArtFailure] that names the layer (RF-22).
class LayerArtReader {
  /// Creates the reader over the repository it reads from.
  const LayerArtReader(this._repository);

  final PlayerRepository _repository;

  /// The art of [layer] for [clips], with the sheet [known] if it was
  /// already read.
  Future<Either<PlayerArtFailure, PlayerLayerArt>> read(
    PlayerLayer layer,
    List<PlayerClip> clips,
    PlayerCatalog catalog, {
    SpriteSheet? known,
  }) async {
    final SpriteSheet sheet;
    if (known != null) {
      sheet = known;
    } else {
      final read = await _repository.loadSheet(layer);
      final loaded = read.toNullable();
      if (loaded == null) return left(read.getLeft().toNullable()!);
      sheet = loaded;
    }

    final files = atlasFiles(layer, sheet, clips, catalog);
    final needed = files.toNullable();
    if (needed == null) return left(files.getLeft().toNullable()!);

    final bytes = <String, Uint8List>{};
    for (final file in needed) {
      final read = await _repository.loadAtlas(layer, file);
      final data = read.toNullable();
      if (data == null) return left(read.getLeft().toNullable()!);
      bytes[file] = data;
    }
    return right(PlayerLayerArt(layer: layer, sheet: sheet, atlasBytes: bytes));
  }

  /// The files of the atlases that [clips] use in [sheet], in the order they
  /// first appear, after checking that the sheet is of [layer], has the
  /// frames per second of [catalog] and has each clip with the frames that
  /// the catalog says, every frame inside an atlas it declares.
  static Either<PlayerArtFailure, List<String>> atlasFiles(
    PlayerLayer layer,
    SpriteSheet sheet,
    List<PlayerClip> clips,
    PlayerCatalog catalog,
  ) {
    PlayerArtFailure wrong(String detail) => PlayerArtFailure(layer, detail);

    if (sheet.model != layer.modelId) {
      return left(wrong('the JSON is of the model ${sheet.model}'));
    }
    if (sheet.fps != catalog.fps) {
      return left(
        wrong(
          'the art has ${sheet.fps} frames per second and the catalog '
          '${catalog.fps}',
        ),
      );
    }
    final atlases = {for (final atlas in sheet.atlases) atlas.name: atlas};
    final files = <String>{};
    for (final (animation, facing) in clips) {
      final spec = catalog.specOf(animation);
      final clip = sheet.animations[animation.wire];
      if (spec == null || clip == null) {
        return left(wrong('the animation ${animation.wire} is not in its art'));
      }
      final frames = clip.frames[facing.name];
      if (frames == null) {
        return left(
          wrong(
            'the animation ${animation.wire} is not in the direction '
            '${facing.name}',
          ),
        );
      }
      final expected = spec.frames(catalog.fps);
      if (frames.length != expected) {
        return left(
          wrong(
            'the animation ${animation.wire} has ${frames.length} frames in '
            'the direction ${facing.name} and the catalog says $expected',
          ),
        );
      }
      for (final frame in frames) {
        if (frame.empty) continue;
        final atlas = atlases[frame.atlas];
        if (atlas == null) {
          return left(
            wrong(
              'the frame ${frame.name} is in the atlas ${frame.atlas}, which '
              'the art does not declare',
            ),
          );
        }
        final rect = frame.rect;
        if (rect.x < 0 ||
            rect.y < 0 ||
            rect.width <= 0 ||
            rect.height <= 0 ||
            rect.x + rect.width > atlas.width ||
            rect.y + rect.height > atlas.height) {
          return left(
            wrong('the frame ${frame.name} is outside its atlas ${atlas.name}'),
          );
        }
        files.add(atlas.file);
      }
    }
    return right(files.toList());
  }
}
