import 'package:equatable/equatable.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_wander_rules.dart';

/// One scene of the game: how many hens it has and the seed that places them.
class SceneSpec extends Equatable {
  /// Creates the scene.
  const SceneSpec({
    required this.id,
    required this.henCount,
    required this.seed,
  });

  /// The most hens a scene can have (spec 008, RF-17).
  static const maxHens = 29;

  /// Id of the scene (the name of its map).
  final String id;

  /// Number of hens, from 0 to [maxHens].
  final int henCount;

  /// Seed of the random choices of the scene.
  final int seed;

  @override
  List<Object?> get props => [id, henCount, seed];
}

/// The scenes of the game and the rules of the hens that live in them.
class WorldScenes extends Equatable {
  /// Creates the scenes.
  const WorldScenes({required this.hen, required this.scenes});

  /// How the hens wander.
  final HenWanderRules hen;

  /// The scenes, in the order of the file.
  final List<SceneSpec> scenes;

  /// The scene [id], or null if there is none.
  SceneSpec? byId(String id) {
    for (final scene in scenes) {
      if (scene.id == id) return scene;
    }
    return null;
  }

  @override
  List<Object?> get props => [hen, scenes];
}
