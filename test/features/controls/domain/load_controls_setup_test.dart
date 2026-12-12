import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/usecases/load_controls_setup.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/usecases/load_map.dart';

import '../../../support/mock_controls_repository.dart';
import '../../../support/test_action_rules.dart';

class MockLoadMap extends Mock implements LoadMap {}

void main() {
  const controls = ControlsRules(
    joystickBaseDp: 112,
    joystickThumbDp: 48,
    joystickRestOpacity: 0.4,
    restZoneDp: 128,
    holdMilliseconds: 200,
    tapSlopDp: 8,
    runTiltThreshold: 0.5,
    walkTilesPerSecond: 1.6,
    runTilesPerSecond: 3.5,
    walkTiredTilesPerSecond: 0.96,
    pathCellTiles: 0.5,
    stuckSeconds: 0.5,
    dogMinTiles: 2,
    dogMaxTiles: 3,
    dogTilesPerSecond: 4,
    dogRepathSeconds: 0.5,
  );
  const camera = CameraRules(
    zoom: 1,
    settleSeconds: 0.3,
    centralZoneFraction: 0.5,
    snapDp: 0.5,
    followerWeight: 0.25,
  );
  const mapRules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
    cameraMarginTiles: 2,
    cameraMarginVerticalTiles: 2,
  );
  const map = WorldMap(
    fileName: 'mapa_grande.tmx',
    widthInTiles: 48,
    heightInTiles: 36,
    rules: mapRules,
    objects: [],
    collisions: [],
  );

  late MockLoadMap loadMap;
  late MockControlsRepository repository;
  late LoadControlsSetup loadSetup;

  setUpAll(() {
    registerFallbackValue(const LoadMapParams(fileName: 'x'));
  });

  setUp(() {
    loadMap = MockLoadMap();
    repository = MockControlsRepository();
    loadSetup = LoadControlsSetup(loadMap: loadMap, repository: repository);
    when(() => loadMap(any())).thenAnswer((_) async => right(map));
    when(
      () => repository.loadControlsRules(),
    ).thenAnswer((_) async => right(controls));
    when(
      () => repository.loadCameraRules(),
    ).thenAnswer((_) async => right(camera));
    when(
      () => repository.loadActionRules(),
    ).thenAnswer((_) async => right(testActionRules));
  });

  DesignDataFailure failureOf(String file, String path, String reason) =>
      DesignDataFailure([
        DesignDataIssue(file: file, path: path, reason: reason),
      ]);

  Future<Either<Failure, ControlsSetup>> run([
    String fileName = 'mapa_grande.tmx',
  ]) => loadSetup(LoadControlsSetupParams(fileName: fileName));

  List<String> issuesOf(Either<Failure, ControlsSetup> result) =>
      (result.getLeft().toNullable()! as DesignDataFailure).issues
          .map((i) => '${i.file} · ${i.path} · ${i.reason}')
          .toList();

  group('with everything right', () {
    test('gives the map and the two sets of rules together', () async {
      final result = await run();

      final setup = result.getRight().toNullable()!;
      expect(setup.map, map);
      expect(setup.controls, controls);
      expect(setup.camera, camera);
      expect(setup.action, testActionRules);
    });

    test(
      'asks for the map with its start and its walkable zone required',
      () async {
        await run();

        verify(
          () => loadMap(
            const LoadMapParams(
              fileName: 'mapa_grande.tmx',
              requireStart: true,
              requireWalkable: true,
            ),
          ),
        ).called(1);
      },
    );

    test('asks for the map that it is given', () async {
      await run('otro.tmx');

      verify(
        () => loadMap(
          const LoadMapParams(
            fileName: 'otro.tmx',
            requireStart: true,
            requireWalkable: true,
          ),
        ),
      ).called(1);
    });

    test('a map with no objects and no zones is valid too (empty)', () async {
      final result = await run();

      expect(result.getRight().toNullable()!.map.objects, isEmpty);
      expect(result.getRight().toNullable()!.map.collisions, isEmpty);
    });
  });

  group('with something wrong', () {
    test(
      'in the map, says it with the file, the layer and the reason',
      () async {
        when(() => loadMap(any())).thenAnswer(
          (_) async => left(
            failureOf('mapa_grande.tmx', 'layer "limites"', 'is required'),
          ),
        );

        final result = await run();

        expect(issuesOf(result), [
          'mapa_grande.tmx · layer "limites" · is required',
        ]);
      },
    );

    test('in the rules of the controls, says it', () async {
      when(() => repository.loadControlsRules()).thenAnswer(
        (_) async => left(
          failureOf(
            'controls_rules.json',
            'holdMilliseconds',
            'must be a positive integer',
          ),
        ),
      );

      final result = await run();

      expect(issuesOf(result), [
        'controls_rules.json · holdMilliseconds · must be a positive integer',
      ]);
    });

    test('in the rules of the action, says it', () async {
      when(() => repository.loadActionRules()).thenAnswer(
        (_) async => left(
          failureOf('action_rules.json', 'reachTiles', 'must be positive'),
        ),
      );

      final result = await run();

      expect(issuesOf(result), [
        'action_rules.json · reachTiles · must be positive',
      ]);
    });

    test('in the rules of the action and the camera, says both', () async {
      when(() => repository.loadCameraRules()).thenAnswer(
        (_) async =>
            left(failureOf('camera_rules.json', 'zoom', 'is required')),
      );
      when(() => repository.loadActionRules()).thenAnswer(
        (_) async => left(failureOf('action_rules.json', 'holdDp', 'bad')),
      );

      expect(issuesOf(await run()), [
        'camera_rules.json · zoom · is required',
        'action_rules.json · holdDp · bad',
      ]);
    });

    test(
      'in the action rules, with a failure that is not about data',
      () async {
        const failure = StorageFailure('the disk');
        when(
          () => repository.loadActionRules(),
        ).thenAnswer((_) async => left(failure));

        expect((await run()).getLeft().toNullable(), failure);
      },
    );

    test('in the rules of the camera, says it', () async {
      when(() => repository.loadCameraRules()).thenAnswer(
        (_) async => left(
          failureOf(
            'camera_rules.json',
            'followerWeight',
            'must be a number from 0 to 1',
          ),
        ),
      );

      final result = await run();

      expect(issuesOf(result), [
        'camera_rules.json · followerWeight · must be a number from 0 to 1',
      ]);
    });

    test(
      'in the three of them, says all of it together, in that order',
      () async {
        when(() => loadMap(any())).thenAnswer(
          (_) async => left(
            const DesignDataFailure([
              DesignDataIssue(
                file: 'map_rules.json',
                path: 'tileWidth',
                reason: 'is required',
              ),
              DesignDataIssue(
                file: 'mapa_grande.tmx',
                path: 'inicio',
                reason: 'is required',
              ),
            ]),
          ),
        );
        when(() => repository.loadControlsRules()).thenAnswer(
          (_) async => left(
            failureOf('controls_rules.json', 'tapSlopDp', 'is required'),
          ),
        );
        when(() => repository.loadCameraRules()).thenAnswer(
          (_) async =>
              left(failureOf('camera_rules.json', 'zoom', 'is required')),
        );

        final result = await run();

        expect(issuesOf(result), [
          'controls_rules.json · tapSlopDp · is required',
          'camera_rules.json · zoom · is required',
          'map_rules.json · tileWidth · is required',
          'mapa_grande.tmx · inicio · is required',
        ]);
      },
    );

    test(
      'in the rules, still judges the map and says what is wrong in it',
      () async {
        when(() => repository.loadCameraRules()).thenAnswer(
          (_) async =>
              left(failureOf('camera_rules.json', 'zoom', 'is required')),
        );
        when(() => loadMap(any())).thenAnswer(
          (_) async =>
              left(failureOf('mapa_grande.tmx', 'inicio', 'is required')),
        );

        final result = await run();

        expect(issuesOf(result), hasLength(2));
        verify(() => loadMap(any())).called(1);
      },
    );

    test('with a failure that is not about data, gives it as it is', () async {
      const failure = StorageFailure('the disk');
      when(
        () => repository.loadControlsRules(),
      ).thenAnswer((_) async => left(failure));

      final result = await run();

      expect(result.getLeft().toNullable(), failure);
    });

    test(
      'in the camera rules, with a failure that is not about data too',
      () async {
        const failure = UnexpectedFailure('boom');
        when(
          () => repository.loadCameraRules(),
        ).thenAnswer((_) async => left(failure));

        expect((await run()).getLeft().toNullable(), failure);
      },
    );

    test('in the map, with a failure that is not about data too', () async {
      const failure = StorageFailure('the disk');
      when(() => loadMap(any())).thenAnswer((_) async => left(failure));

      expect((await run()).getLeft().toNullable(), failure);
    });

    test(
      'a failure that is not about data wins over the issues of data',
      () async {
        const failure = StorageFailure('the disk');
        when(() => repository.loadControlsRules()).thenAnswer(
          (_) async => left(failureOf('controls_rules.json', 'a', 'b')),
        );
        when(() => loadMap(any())).thenAnswer((_) async => left(failure));

        expect((await run()).getLeft().toNullable(), failure);
      },
    );
  });

  group('LoadControlsSetupParams', () {
    test('compare by value', () {
      expect(
        const LoadControlsSetupParams(fileName: 'a.tmx'),
        const LoadControlsSetupParams(fileName: 'a.tmx'),
      );
      expect(
        const LoadControlsSetupParams(fileName: 'a.tmx'),
        isNot(const LoadControlsSetupParams(fileName: 'b.tmx')),
      );
    });
  });
}
