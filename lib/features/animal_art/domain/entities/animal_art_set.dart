import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';

/// The art of one animal, loaded: what the game says about it, its sheet and
/// the bytes of the PNG of each atlas (not decoded: the game does that).
class AnimalArtAsset extends Equatable {
  /// Creates the asset.
  const AnimalArtAsset({
    required this.art,
    required this.sheet,
    required this.atlasBytes,
  });

  /// The animal, as `animal_art.json` describes it.
  final AnimalArt art;

  /// The frames, as the JSON of its model describes them.
  final SpriteSheet sheet;

  /// The PNG of each atlas, by file name.
  final Map<String, Uint8List> atlasBytes;

  @override
  List<Object?> get props => [art, sheet, atlasBytes];
}

/// The rules of the animals and the art that was loaded, by id of animal.
class AnimalArtSet extends Equatable {
  /// Creates the set.
  const AnimalArtSet({required this.catalog, required this.assets});

  /// The catalog it was loaded from.
  final AnimalCatalog catalog;

  /// The art of each animal that was asked for.
  final Map<String, AnimalArtAsset> assets;

  @override
  List<Object?> get props => [catalog, assets];
}
