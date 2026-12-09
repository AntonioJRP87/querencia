import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/guard.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/world_scene/data/datasources/world_scenes_source.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';
import 'package:querencia/features/world_scene/domain/repositories/world_scene_repository.dart';

/// [WorldSceneRepository] that reads `world_scenes.json`.
///
/// The source already says what is wrong with the file as issues of that
/// file. Whatever else could fail while reading is logged and also becomes an
/// issue of the file, so nothing is thrown towards the use case.
class WorldSceneRepositoryImpl implements WorldSceneRepository {
  /// Creates the repository.
  const WorldSceneRepositoryImpl({
    required this._source,
    required this._logger,
  });

  final WorldScenesSource _source;
  final AppLogger _logger;

  @override
  Future<Either<Failure, WorldScenes>> loadScenes() async {
    final read = await guard<Either<Failure, WorldScenes>>(
      _source.load,
      logger: _logger,
      onError: (error, stackTrace) => DesignDataFailure([
        DesignDataIssue(
          file: 'world_scenes.json',
          path: '',
          reason: 'cannot be read: $error',
        ),
      ]),
    );
    return read.flatMap((loaded) => loaded);
  }
}
