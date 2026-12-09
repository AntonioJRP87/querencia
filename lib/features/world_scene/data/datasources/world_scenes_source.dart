import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/data/datasources/rules_file_reader.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_wander_rules.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';

/// Reads the scenes and the rules of the hens from
/// `assets/data/world_scenes.json`.
///
/// Whatever is wrong comes back as issues of that file, all together,
/// including the values that contradict each other (a longest rest shorter
/// than the shortest, weights that are all 0, more hens than a scene admits,
/// two scenes with the same id).
class WorldScenesSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  WorldScenesSource({AssetBundle? bundle})
    : _reader = RulesFileReader(fileName: 'world_scenes.json', bundle: bundle);

  final RulesFileReader _reader;

  /// Loads and checks the scenes.
  Future<Either<Failure, WorldScenes>> load() async {
    final read = await _reader.read();
    final fields = read.toNullable();
    if (fields == null) return left(read.getLeft().toNullable()!);

    final hen = _hen(fields);
    final scenes = _scenes(fields);
    if (fields.hasIssues) return left(fields.failure);
    return right(WorldScenes(hen: hen!, scenes: scenes!));
  }

  HenWanderRules? _hen(RulesFields file) {
    final f = file.nested('hen');
    if (f == null) return null;
    final restMin = f.positiveNumber('restMinSeconds');
    final restMax = f.positiveNumber('restMaxSeconds');
    final walkMax = f.positiveNumber('walkMaxTiles');
    final eatMin = f.positiveNumber('eatMinSeconds');
    final eatMax = f.positiveNumber('eatMaxSeconds');
    final restWeight = f.nonNegativeNumber('restWeight');
    final walkWeight = f.nonNegativeNumber('walkWeight');
    final eatWeight = f.nonNegativeNumber('eatWeight');
    final recompute = f.positiveNumber('recomputeSeconds');
    final separation = f.nonNegativeNumber('separationTiles');
    if (restMin != null && restMax != null && restMax < restMin) {
      f.issue('restMaxSeconds', 'must not be less than restMinSeconds');
    }
    if (eatMin != null && eatMax != null && eatMax < eatMin) {
      f.issue('eatMaxSeconds', 'must not be less than eatMinSeconds');
    }
    if (restWeight != null &&
        walkWeight != null &&
        eatWeight != null &&
        restWeight + walkWeight + eatWeight <= 0) {
      f.issue('restWeight', 'the three weights cannot all be 0');
    }
    if (restMin == null ||
        restMax == null ||
        walkMax == null ||
        eatMin == null ||
        eatMax == null ||
        restWeight == null ||
        walkWeight == null ||
        eatWeight == null ||
        recompute == null ||
        separation == null ||
        f.hasIssues) {
      return null;
    }
    return HenWanderRules(
      restMinSeconds: restMin,
      restMaxSeconds: restMax,
      walkMaxTiles: walkMax,
      eatMinSeconds: eatMin,
      eatMaxSeconds: eatMax,
      restWeight: restWeight,
      walkWeight: walkWeight,
      eatWeight: eatWeight,
      recomputeSeconds: recompute,
      separationTiles: separation,
    );
  }

  List<SceneSpec>? _scenes(RulesFields file) {
    final items = file.objects('scenes');
    if (items == null) return null;
    final scenes = <SceneSpec>[];
    final ids = <String>{};
    for (final f in items) {
      final id = f.nonEmptyString('id');
      final count = f.nonNegativeInt('henCount');
      final seed = f.nonNegativeInt('seed');
      if (id != null && !ids.add(id)) f.issue('id', 'is repeated: $id');
      if (count != null && count > SceneSpec.maxHens) {
        f.issue('henCount', 'must be ${SceneSpec.maxHens} or fewer');
      }
      if (id != null && count != null && seed != null) {
        scenes.add(SceneSpec(id: id, henCount: count, seed: seed));
      }
    }
    return scenes;
  }
}
