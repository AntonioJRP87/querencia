import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';

/// Where the catalog and the art of the player come from.
abstract interface class PlayerRepository {
  /// The catalog, checked against the index of the art (RF-2, RF-3).
  Future<Either<Failure, PlayerCatalog>> loadCatalog();

  /// The JSON of the art of [layer], already read.
  Future<Either<PlayerArtFailure, SpriteSheet>> loadSheet(PlayerLayer layer);

  /// The PNG [file] of an atlas of [layer].
  Future<Either<PlayerArtFailure, Uint8List>> loadAtlas(
    PlayerLayer layer,
    String file,
  );
}
