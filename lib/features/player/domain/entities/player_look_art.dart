import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';

/// The art of one layer of the player, as it was read: its sheet and the PNG
/// of the atlases that some clips need, by file name.
class PlayerLayerArt extends Equatable {
  /// Creates the art of [layer].
  const PlayerLayerArt({
    required this.layer,
    required this.sheet,
    required this.atlasBytes,
  });

  /// The layer.
  final PlayerLayer layer;

  /// What the JSON of the layer says.
  final SpriteSheet sheet;

  /// The PNG of each atlas that was read, by file name. Only the atlases
  /// that the clips asked for use; an empty frame has no atlas.
  final Map<String, Uint8List> atlasBytes;

  @override
  List<Object?> get props => [layer, sheet, atlasBytes];
}

/// The art of a look of the player (spec 010, RF-21): the sheet of each of
/// its layers and the atlases of the clips always loaded (rest, walk, or
/// walk without energy, and run, in the 8 directions).
class PlayerLookArt extends Equatable {
  /// Creates the art of [look].
  const PlayerLookArt({
    required this.look,
    required this.tired,
    required this.layers,
  });

  /// The look.
  final PlayerLook look;

  /// Whether walking without energy was loaded in place of walking.
  final bool tired;

  /// The art of each layer, in the order of `PlayerLayers`.
  final List<PlayerLayerArt> layers;

  /// The sheet of each layer, to load other clips without reading them again.
  Map<PlayerLayer, SpriteSheet> get sheets => {
    for (final art in layers) art.layer: art.sheet,
  };

  @override
  List<Object?> get props => [look, tired, layers];
}

/// The art of a clip asked for when it is needed (spec 010, D-1): its
/// layers, with the atlases of [animation] in the direction [facing] only.
class PlayerClipArt extends Equatable {
  /// Creates the art of a clip.
  const PlayerClipArt({
    required this.animation,
    required this.facing,
    required this.layers,
  });

  /// The animation.
  final PlayerAnimation animation;

  /// The direction.
  final AnimalFacing facing;

  /// The art of each layer of the clip, in the order of `PlayerLayers`.
  final List<PlayerLayerArt> layers;

  @override
  List<Object?> get props => [animation, facing, layers];
}
