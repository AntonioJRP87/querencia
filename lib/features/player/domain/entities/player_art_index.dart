import 'package:equatable/equatable.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';

/// What art of the player there is (`assets/player/player_art_index.json`,
/// made by the export in the CI): for each model, its animations, and for
/// each one, its directions with their number of frames.
///
/// It lets the catalog be checked against the art (RF-3) without reading the
/// art of every layer when the game starts.
class PlayerArtIndex extends Equatable {
  /// Creates the index from its [models].
  const PlayerArtIndex(this.models);

  /// The frames of each clip, by model, animation and direction.
  final Map<String, Map<PlayerAnimation, Map<AnimalFacing, int>>> models;

  /// Whether there is art of [modelId].
  bool has(String modelId) => models.containsKey(modelId);

  /// The frames of [animation] facing [facing] in [modelId], or `null` if
  /// there are none.
  int? frameCount(
    String modelId,
    PlayerAnimation animation,
    AnimalFacing facing,
  ) => models[modelId]?[animation]?[facing];

  @override
  List<Object?> get props => [models];
}
