import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';

/// Where the scenes of the game come from.
// A named single-method contract: the use case depends on it.
// ignore: one_member_abstracts
abstract interface class WorldSceneRepository {
  /// The scenes and the rules of the hens.
  Future<Either<Failure, WorldScenes>> loadScenes();
}
