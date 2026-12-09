import 'package:get_it/get_it.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/world_scene/data/datasources/world_scenes_source.dart';
import 'package:querencia/features/world_scene/data/repositories/world_scene_repository_impl.dart';
import 'package:querencia/features/world_scene/domain/repositories/world_scene_repository.dart';
import 'package:querencia/features/world_scene/domain/usecases/load_world_scene.dart';

/// Registers the loading of the scenes of the game (spec 008): the source, the
/// repository and the use case, as lazy singletons.
///
/// Only `registerDebugTools` calls this: the hens of the big map are only in
/// the dev flavor.
void registerWorldScene(GetIt container) {
  container
    ..registerLazySingleton<WorldScenesSource>(WorldScenesSource.new)
    ..registerLazySingleton<WorldSceneRepository>(
      () => WorldSceneRepositoryImpl(
        source: container<WorldScenesSource>(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<LoadWorldScene>(
      () => LoadWorldScene(repository: container<WorldSceneRepository>()),
    );
}
