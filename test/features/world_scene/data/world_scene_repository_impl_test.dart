import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/world_scene/data/datasources/world_scenes_source.dart';
import 'package:querencia/features/world_scene/data/repositories/world_scene_repository_impl.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';

import '../../../support/fake_app_logger.dart';
import '../../../support/fake_asset_bundle.dart';

class _ThrowingSource extends WorldScenesSource {
  @override
  Future<Either<Failure, WorldScenes>> load() =>
      throw StateError('nobody expected');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const path = 'assets/data/world_scenes.json';
  late FakeAppLogger logger;

  setUp(() => logger = FakeAppLogger());

  test('gives the scenes of the file', () async {
    final repository = WorldSceneRepositoryImpl(
      source: WorldScenesSource(
        bundle: FakeAssetBundle({path: File(path).readAsStringSync()}),
      ),
      logger: logger,
    );

    final scenes = (await repository.loadScenes()).toNullable()!;

    expect(scenes.byId('mapa_grande'), isNotNull);
    expect(logger.errors, isEmpty);
  });

  test('gives what is wrong with the file as it is', () async {
    final repository = WorldSceneRepositoryImpl(
      source: WorldScenesSource(bundle: FakeAssetBundle({path: '{oops'})),
      logger: logger,
    );

    final failure = (await repository.loadScenes()).getLeft().toNullable()!;

    expect(failure, isA<DesignDataFailure>());
  });

  test(
    'makes an issue of the file of what nobody expected, and logs it',
    () async {
      final repository = WorldSceneRepositoryImpl(
        source: _ThrowingSource(),
        logger: logger,
      );

      final failure =
          (await repository.loadScenes()).getLeft().toNullable()!
              as DesignDataFailure;

      expect(failure.issues.single.file, 'world_scenes.json');
      expect(failure.issues.single.reason, contains('nobody expected'));
      expect(logger.errors, hasLength(1));
    },
  );
}
