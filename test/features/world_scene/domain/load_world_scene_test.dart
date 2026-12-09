import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_wander_rules.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';
import 'package:querencia/features/world_scene/domain/usecases/load_world_scene.dart';

import '../../../support/mock_world_scene_repository.dart';

class _Unexpected extends Failure {
  const _Unexpected() : super('boom');
}

void main() {
  const hen = HenWanderRules(
    restMinSeconds: 2,
    restMaxSeconds: 6,
    walkMaxTiles: 3,
    eatMinSeconds: 1,
    eatMaxSeconds: 3,
    restWeight: 50,
    walkWeight: 30,
    eatWeight: 20,
    recomputeSeconds: 2,
    separationTiles: 0.5,
  );
  const big = SceneSpec(id: 'mapa_grande', henCount: 10, seed: 7);
  const small = SceneSpec(id: 'mapa_prueba', henCount: 0, seed: 1);

  late MockWorldSceneRepository repository;
  late LoadWorldScene loadScene;

  setUp(() {
    repository = MockWorldSceneRepository();
    loadScene = LoadWorldScene(repository: repository);
  });

  test(
    'gives the scene that is asked for with the rules of the hens',
    () async {
      when(() => repository.loadScenes()).thenAnswer(
        (_) async => right(const WorldScenes(hen: hen, scenes: [small, big])),
      );

      final result = await loadScene(
        const LoadWorldSceneParams(sceneId: 'mapa_grande'),
      );

      expect(
        result.toNullable(),
        const WorldSceneSetup(scene: big, hen: hen),
      );
    },
  );

  test('a scene that is not in the file is an issue of the file', () async {
    when(() => repository.loadScenes()).thenAnswer(
      (_) async => right(const WorldScenes(hen: hen, scenes: [big])),
    );

    final result = await loadScene(
      const LoadWorldSceneParams(sceneId: 'mapa_nuevo'),
    );
    final failure = result.getLeft().toNullable()! as DesignDataFailure;

    expect(failure.issues.single.file, 'world_scenes.json');
    expect(failure.issues.single.reason, contains('mapa_nuevo'));
  });

  test('a failure of the file is given as it is', () async {
    when(
      () => repository.loadScenes(),
    ).thenAnswer((_) async => left(const _Unexpected()));

    final result = await loadScene(
      const LoadWorldSceneParams(sceneId: 'mapa_grande'),
    );

    expect(result.getLeft().toNullable(), isA<_Unexpected>());
  });
}
