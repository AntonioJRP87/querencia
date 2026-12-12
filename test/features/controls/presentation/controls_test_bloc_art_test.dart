import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_failure.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_set.dart';
import 'package:querencia/features/animal_art/domain/usecases/load_animal_art.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/usecases/load_controls_setup.dart';
import 'package:querencia/features/controls/domain/usecases/validate_action_texts.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_bloc.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_wander_rules.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';
import 'package:querencia/features/world_scene/domain/usecases/load_world_scene.dart';
import 'package:querencia/game/art/art_bundle.dart';
import 'package:querencia/game/art/atlas_loader.dart';

import '../../../support/fake_animal_art.dart';
import '../../../support/fake_app_logger.dart';
import '../../../support/fake_game_clock.dart';
import '../../../support/test_action_rules.dart';
import '../../../support/world_time_inputs_fixture.dart';

class _MockLoadControlsSetup extends Mock implements LoadControlsSetup {}

class _MockValidateActionTexts extends Mock implements ValidateActionTexts {}

class _MockLoadAnimalArt extends Mock implements LoadAnimalArt {}

class _MockLoadWorldScene extends Mock implements LoadWorldScene {}

/// A bundle that says whether it was freed.
class _SpyBundle extends ArtBundle {
  _SpyBundle(AnimalArtSet set) : super(set: set, atlases: AtlasLoader());

  int disposed = 0;

  @override
  void dispose() {
    disposed++;
    super.dispose();
  }
}

void main() {
  late _MockLoadControlsSetup loadSetup;
  late _MockValidateActionTexts validateTexts;
  late _MockLoadAnimalArt loadArt;
  late _MockLoadWorldScene loadScene;
  late FakeAppLogger logger;
  late FakeGameClock clock;
  late _SpyBundle bundle;
  late Future<ArtBundle> Function(AnimalArtSet) bundleLoader;

  const setup = ControlsSetup(
    map: WorldMap(
      fileName: 'mapa_grande.tmx',
      widthInTiles: 48,
      heightInTiles: 36,
      rules: MapRules(
        tileWidth: 128,
        tileHeight: 64,
        renderScale: 2,
        testObjectBaseTiles: 0.5,
        cameraMarginTiles: 2,
        cameraMarginVerticalTiles: 2,
      ),
      objects: [],
      collisions: [],
    ),
    controls: ControlsRules(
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
    ),
    camera: CameraRules(
      zoom: 1,
      settleSeconds: 0.3,
      centralZoneFraction: 0.5,
      snapDp: 0.5,
      followerWeight: 0.25,
    ),
    action: testActionRules,
  );

  const scene = WorldSceneSetup(
    scene: SceneSpec(id: 'mapa_grande', henCount: 10, seed: 7),
    hen: HenWanderRules(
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
    ),
  );

  final artSet = AnimalArtSet(
    catalog: const AnimalCatalog(
      rules: fakeAnimalRules,
      animals: [fakeDogArt, fakeHenArt],
    ),
    assets: {
      'dog': AnimalArtAsset(
        art: fakeDogArt,
        sheet: fakeSheet(),
        atlasBytes: {fakeAtlasFile('dog'): Uint8List(0)},
      ),
    },
  );

  setUpAll(() {
    registerFallbackValue(const LoadControlsSetupParams(fileName: 'x'));
    registerFallbackValue(testActionRules);
    registerFallbackValue(const LoadAnimalArtParams(animalIds: []));
    registerFallbackValue(const LoadWorldSceneParams(sceneId: 'x'));
  });

  setUp(() {
    loadSetup = _MockLoadControlsSetup();
    validateTexts = _MockValidateActionTexts();
    loadArt = _MockLoadAnimalArt();
    loadScene = _MockLoadWorldScene();
    logger = FakeAppLogger();
    clock = FakeGameClock();
    bundle = _SpyBundle(artSet);
    bundleLoader = (_) async => bundle;
    when(() => loadSetup(any())).thenAnswer((_) async => right(setup));
    when(() => validateTexts(any())).thenAnswer((_) async => right(unit));
    when(() => loadArt(any())).thenAnswer((_) async => right(artSet));
    when(() => loadScene(any())).thenAnswer((_) async => right(scene));
  });

  ControlsTestBloc build({
    Duration slowLoadAfter = const Duration(seconds: 2),
    bool withArt = true,
  }) => ControlsTestBloc(
    loadSetup: loadSetup,
    validateTexts: validateTexts,
    logger: logger,
    loadArt: withArt ? loadArt : null,
    loadScene: withArt ? loadScene : null,
    clock: clock,
    slowLoadAfter: slowLoadAfter,
    loadBundle: (set) => bundleLoader(set),
  );

  const opened = ControlsTestOpened('mapa_grande.tmx');

  group('with the art', () {
    blocTest<ControlsTestBloc, ControlsTestState>(
      'gives the game with the art, the scene and the hens of the scene',
      build: build,
      act: (bloc) => bloc.add(opened),
      expect: () => [
        ControlsTestState.ready(
          setup,
          JoystickSide.left,
          art: bundle,
          scene: scene,
          hens: 10,
        ),
      ],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'asks for the art of the dog and the hen and for the scene of the big '
      'map',
      build: build,
      act: (bloc) => bloc.add(opened),
      verify: (_) {
        verify(
          () => loadArt(
            const LoadAnimalArtParams(animalIds: ['dog', 'hen', 'player']),
          ),
        ).called(1);
        verify(
          () => loadScene(const LoadWorldSceneParams(sceneId: 'mapa_grande')),
        ).called(1);
      },
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'the game with the art also carries the world time (spec 009, RF-12)',
      build: () {
        final inputs = testWorldTimeInputs();
        final loadWorldTime = MockWorldTimeInputsLoader();
        when(loadWorldTime.call).thenAnswer((_) async => inputs);
        return ControlsTestBloc(
          loadSetup: loadSetup,
          validateTexts: validateTexts,
          logger: logger,
          loadArt: loadArt,
          loadScene: loadScene,
          loadWorldTime: loadWorldTime,
          loadBundle: (set) => bundleLoader(set),
        );
      },
      act: (bloc) => bloc.add(opened),
      expect: () => [
        isA<ControlsTestReady>()
            .having((s) => s.art, 'art', bundle)
            .having((s) => s.worldTime, 'worldTime', isNotNull),
      ],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'does not ask for the art when the setup failed',
      setUp: () => when(() => loadSetup(any())).thenAnswer(
        (_) async => left(const DesignDataFailure([])),
      ),
      build: build,
      act: (bloc) => bloc.add(opened),
      verify: (_) {
        verifyNever(() => loadArt(any()));
        verifyNever(() => loadScene(any()));
      },
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'fails with the model that has no valid art, and logs it',
      setUp: () {
        when(() => loadArt(any())).thenAnswer(
          (_) async => left(
            const AnimalArtFailure(
              AnimalArtProblem.missingFile,
              'border-collie',
              'border-collie.json is missing',
            ),
          ),
        );
      },
      build: build,
      act: (bloc) => bloc.add(opened),
      expect: () => [
        const ControlsTestState.failed(
          AnimalArtFailure(
            AnimalArtProblem.missingFile,
            'border-collie',
            'border-collie.json is missing',
          ),
        ),
      ],
      verify: (_) {
        expect(logger.errors, hasLength(1));
        expect(logger.errors.single.message, contains('border-collie'));
      },
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'fails when the scene is not valid',
      setUp: () {
        when(() => loadScene(any())).thenAnswer(
          (_) async => left(
            const DesignDataFailure([
              DesignDataIssue(
                file: 'world_scenes.json',
                path: 'scenes',
                reason: 'there is no scene "mapa_grande"',
              ),
            ]),
          ),
        );
      },
      build: build,
      act: (bloc) => bloc.add(opened),
      expect: () => [isA<ControlsTestFailed>()],
      verify: (_) => expect(logger.errors, isNotEmpty),
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'fails with the model of an atlas that cannot be decoded',
      setUp: () {
        bundleLoader = (_) async =>
            throw AtlasLoadException(fakeAtlasFile('dog'), 'bad PNG');
      },
      build: build,
      act: (bloc) => bloc.add(opened),
      expect: () => [
        isA<ControlsTestFailed>().having(
          (state) => state.failure,
          'failure',
          isA<AnimalArtFailure>()
              .having((f) => f.model, 'model', 'dog')
              .having((f) => f.problem, 'problem', AnimalArtProblem.undecodable)
              .having((f) => f.detail, 'detail', contains('dog_body_00.png')),
        ),
      ],
      verify: (_) => expect(logger.errors, hasLength(1)),
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'a load that takes long says so, and then it is ready',
      setUp: () {
        final gate = Completer<void>();
        when(() => loadArt(any())).thenAnswer((_) async {
          await gate.future;
          return right(artSet);
        });
        Timer(const Duration(milliseconds: 60), gate.complete);
      },
      build: () => build(slowLoadAfter: const Duration(milliseconds: 15)),
      act: (bloc) => bloc.add(opened),
      wait: const Duration(milliseconds: 120),
      expect: () => [
        const ControlsTestState.loading(slow: true),
        isA<ControlsTestReady>(),
      ],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'a quick load does not say it is slow',
      build: () => build(slowLoadAfter: const Duration(milliseconds: 200)),
      act: (bloc) => bloc.add(opened),
      wait: const Duration(milliseconds: 260),
      expect: () => [isA<ControlsTestReady>()],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'logs how long the art took, from the injected clock',
      setUp: () {
        when(() => loadArt(any())).thenAnswer((_) async {
          clock.advance(const Duration(milliseconds: 2500));
          return right(artSet);
        });
      },
      build: build,
      act: (bloc) => bloc.add(opened),
      verify: (_) {
        final messages = logger.calls
            .where((c) => c.level == 'info')
            .map((c) => c.message);
        expect(messages, contains(contains('2.5 s')));
      },
    );

    test(
      'a slow load that fails goes to failed and stops saying it is slow',
      () async {
        when(() => loadArt(any())).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 40));
          return left(
            const AnimalArtFailure(AnimalArtProblem.missingFile, 'hen', 'x'),
          );
        });
        final bloc = build(slowLoadAfter: const Duration(milliseconds: 10))
          ..add(opened);

        await expectLater(
          bloc.stream,
          emitsInOrder([
            const ControlsTestState.loading(slow: true),
            isA<ControlsTestFailed>(),
          ]),
        );
        await bloc.close();
      },
    );
  });

  group('the hens', () {
    blocTest<ControlsTestBloc, ControlsTestState>(
      'a new number of hens is kept in the state, with the same art',
      build: build,
      act: (bloc) async {
        bloc.add(opened);
        await bloc.stream.first;
        bloc.add(const ControlsTestEvent.henCountChanged(20));
      },
      skip: 1,
      expect: () => [
        ControlsTestState.ready(
          setup,
          JoystickSide.left,
          art: bundle,
          scene: scene,
          hens: 20,
        ),
      ],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'it is kept from 0 to the most that the scene allows',
      build: build,
      act: (bloc) async {
        bloc.add(opened);
        await bloc.stream.first;
        bloc
          ..add(const ControlsTestEvent.henCountChanged(99))
          ..add(const ControlsTestEvent.henCountChanged(-4));
      },
      skip: 1,
      expect: () => [
        ControlsTestState.ready(
          setup,
          JoystickSide.left,
          art: bundle,
          scene: scene,
          hens: SceneSpec.maxHens,
        ),
        ControlsTestState.ready(
          setup,
          JoystickSide.left,
          art: bundle,
          scene: scene,
        ),
      ],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'nothing happens before the game is ready',
      build: build,
      act: (bloc) => bloc.add(const ControlsTestEvent.henCountChanged(5)),
      expect: () => <ControlsTestState>[],
    );

    blocTest<ControlsTestBloc, ControlsTestState>(
      'a change of side keeps the art and the hens',
      build: build,
      act: (bloc) async {
        bloc.add(opened);
        await bloc.stream.first;
        bloc.add(const ControlsTestEvent.sideChanged(JoystickSide.right));
      },
      skip: 1,
      expect: () => [
        ControlsTestState.ready(
          setup,
          JoystickSide.right,
          art: bundle,
          scene: scene,
          hens: 10,
        ),
      ],
    );
  });

  group('freeing the art', () {
    test('closing the bloc frees the atlases', () async {
      final bloc = build()..add(opened);
      await bloc.stream.first;

      await bloc.close();

      expect(bundle.disposed, 1);
    });

    test(
      'closing it while it loads stops the warning of a slow load',
      () async {
        final never = Completer<void>();
        when(() => loadArt(any())).thenAnswer((_) async {
          await never.future;
          return right(artSet);
        });
        final bloc = build(slowLoadAfter: const Duration(milliseconds: 20))
          ..add(opened);
        await Future<void>.delayed(const Duration(milliseconds: 5));
        final states = <ControlsTestState>[];
        final subscription = bloc.stream.listen(states.add);

        await bloc.close();
        await Future<void>.delayed(const Duration(milliseconds: 60));
        await subscription.cancel();

        expect(states, isEmpty);
      },
    );

    test('closing it before the art was loaded frees nothing', () async {
      final bloc = build();

      await bloc.close();

      expect(bundle.disposed, 0);
    });

    test('opening it again frees the art of the first time', () async {
      final bloc = build()..add(opened);
      await bloc.stream.first;
      final second = _SpyBundle(artSet);
      bundleLoader = (_) async => second;

      bloc.add(opened);
      await bloc.stream.firstWhere(
        (s) => s is ControlsTestReady && s.art == second,
      );

      expect(bundle.disposed, 1);
      await bloc.close();
      expect(second.disposed, 1);
    });
  });

  group('without the art', () {
    blocTest<ControlsTestBloc, ControlsTestState>(
      'it is as it always was: the game with the test dog',
      build: () => build(withArt: false),
      act: (bloc) => bloc.add(opened),
      expect: () => [const ControlsTestState.ready(setup, JoystickSide.left)],
      verify: (_) => verifyNever(() => loadArt(any())),
    );
  });
}
