import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_wander_rules.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';
import 'package:querencia/features/world_scene/domain/repositories/world_scene_repository.dart';

/// What `LoadWorldScene` needs: the id of the scene (the name of its map).
class LoadWorldSceneParams extends Equatable {
  /// Creates the request to load the scene [sceneId].
  const LoadWorldSceneParams({required this.sceneId});

  /// Id of the scene, as in `world_scenes.json`.
  final String sceneId;

  @override
  List<Object?> get props => [sceneId];
}

/// A scene and the rules of the hens that live in it.
class WorldSceneSetup extends Equatable {
  /// Creates the setup.
  const WorldSceneSetup({required this.scene, required this.hen});

  /// The scene: how many hens and the seed that places them.
  final SceneSpec scene;

  /// How the hens wander.
  final HenWanderRules hen;

  @override
  List<Object?> get props => [scene, hen];
}

/// Loads one scene of the game with the rules of its hens (spec 008, RF-17,
/// RF-19).
///
/// A scene that is not in `world_scenes.json` is an error of configuration
/// of that file, not a scene with no hens: the team has to see it. Whatever
/// is wrong with the file comes as it is, all together.
class LoadWorldScene implements UseCase<WorldSceneSetup, LoadWorldSceneParams> {
  /// Creates the use case.
  const LoadWorldScene({required this._repository});

  final WorldSceneRepository _repository;

  @override
  Future<Either<Failure, WorldSceneSetup>> call(
    LoadWorldSceneParams params,
  ) async {
    final loaded = await _repository.loadScenes();
    final scenes = loaded.toNullable();
    if (scenes == null) return left(loaded.getLeft().toNullable()!);

    final scene = scenes.byId(params.sceneId);
    if (scene == null) {
      return left(
        DesignDataFailure([
          DesignDataIssue(
            file: 'world_scenes.json',
            path: 'scenes',
            reason: 'there is no scene "${params.sceneId}"',
          ),
        ]),
      );
    }
    return right(WorldSceneSetup(scene: scene, hen: scenes.hen));
  }
}
