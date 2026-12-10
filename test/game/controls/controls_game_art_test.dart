import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_action.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_wander_rules.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';
import 'package:querencia/features/world_scene/domain/usecases/load_world_scene.dart';
import 'package:querencia/game/art/animal_actor.dart';
import 'package:querencia/game/controls/components/dog_test_component.dart';
import 'package:querencia/game/controls/components/player_test_component.dart';
import 'package:querencia/game/controls/controls_game.dart';
import 'package:querencia/game/map/depth_priority.dart';
import 'package:querencia/game/measure/frame_probe.dart';
import 'package:querencia/game/measure/scene_stats.dart';

import '../../support/controls_game_harness.dart';
import '../../support/fake_animal_art.dart';
import '../../support/fake_app_logger.dart';

/// The real dog and the hens in the game of the controls (spec 008, RF-6, 8,
/// 9, 16, 17, 18): the art is given to the game and the dog keeps what the
/// specs 004 and 005 say.
void main() {
  late ControlsGameHarness h;
  late FakeAppLogger logger;

  setUpAll(() async {
    h = await ControlsGameHarness.load();
  });

  setUp(() => logger = FakeAppLogger());

  Future<ControlsGame> pump(
    WidgetTester tester, {
    bool withArt = true,
    bool withPlayer = false,
    WorldSceneSetup? scene,
  }) async {
    final art = withArt
        ? await loadFakeArt(tester, withPlayer: withPlayer)
        : null;
    return h.pump(tester, logger: logger, art: art, scene: scene);
  }

  /// Runs to the right with a finger held in the zone of the joystick.
  Future<void> run(
    WidgetTester tester,
    ControlsGame game,
    int ms, {
    void Function()? onStep,
  }) async {
    game.pointerDown(1, Vector2(200, 250));
    await h.advance(tester, game, 200);
    game.pointerMove(1, Vector2(220, 250));
    await h.advance(tester, game, ms, step: 20, onStep: onStep);
  }

  group('without art', () {
    testWidgets('the dog is still the test one', (tester) async {
      final game = await pump(tester, withArt: false);

      expect(game.dog, isA<DogTestComponent>());
    });
  });

  group('the real player', () {
    testWidgets('without its art the player is still the test capsule', (
      tester,
    ) async {
      final game = await pump(tester);

      expect(game.player, isA<PlayerTestComponent>());
    });

    testWidgets('with its art the player is an animal actor of the world', (
      tester,
    ) async {
      final game = await pump(tester, withPlayer: true);

      final player = game.player;
      expect(player, isA<AnimalActor>());
      expect((player as AnimalActor).id, 'player');
      expect(player.parent, isNotNull);
      expect(player.shadow.parent, isNotNull);
      expect(game.dog.order, player.order + 1);
    });

    testWidgets('it is not one of the animals that the counter counts', (
      tester,
    ) async {
      final game = await pump(tester, withPlayer: true);
      await h.advance(tester, game, 600);

      // The dog alone: the player is not an animal of the scene.
      expect(game.stats.value.total, 1);
    });

    testWidgets('it walks while the finger runs it and rests when it stops', (
      tester,
    ) async {
      final game = await pump(tester, withPlayer: true);
      final player = game.player as AnimalActor;
      expect(player.animation, 'idle');

      await run(tester, game, 1500);
      expect(player.animation, anyOf('walk', 'run'));

      game.pointerUp(1);
      await h.advance(tester, game, 1000, step: 20);
      expect(player.animation, 'idle');
    });

    testWidgets('it holds its animation in the background', (tester) async {
      final game = await pump(tester, withPlayer: true);
      final player = game.player as AnimalActor;

      game.lifecycleStateChange(AppLifecycleState.paused);
      expect(player.paused, isTrue);
      game.lifecycleStateChange(AppLifecycleState.resumed);
      expect(player.paused, isFalse);
    });
  });

  group('with art', () {
    testWidgets('the dog is the real one, in the world, after the player', (
      tester,
    ) async {
      final game = await pump(tester);

      expect(game.dog, isA<AnimalActor>());
      expect(game.dog.parent, isNotNull);
      expect(game.dog.order, game.player.order + 1);
      expect(
        game.dog.priority,
        depthPriority(
          base: game.dog.base,
          order: h.fixture.world.objects.length + 1,
        ),
      );
      expect((game.dog as AnimalActor).shadow.parent, game.world);
    });

    testWidgets('starts between 2 and 3 tiles of the player', (tester) async {
      final game = await pump(tester);

      expect(
        h.distance(game.dog.base, game.player.base),
        inInclusiveRange(2, 3),
      );
    });

    testWidgets('follows the player and stops between 2 and 3 tiles', (
      tester,
    ) async {
      final game = await pump(tester);

      await run(tester, game, 4000);
      game.pointerUp(1);
      await h.advance(tester, game, 6000, step: 50);

      final d = h.distance(game.dog.base, game.player.base);
      expect(d, inInclusiveRange(2, 3.05));
    });

    testWidgets('moves with the animation of its speed and rests when it '
        'stops', (tester) async {
      final game = await pump(tester);
      final dog = game.dog as AnimalActor;
      final seen = <String>{};

      // While the player runs away the dog goes after it.
      await run(tester, game, 5000, onStep: () => seen.add(dog.animation));
      game.pointerUp(1);
      await h.advance(
        tester,
        game,
        6000,
        step: 50,
        onStep: () => seen.add(dog.animation),
      );

      expect(seen.intersection({'walk', 'run'}), isNotEmpty);
      expect(dog.animation, 'idle');
    });

    testWidgets('the button says "Acariciar" and the contour goes round the '
        'dog', (tester) async {
      final game = await pump(tester);
      final start = game.player.base;
      final f = game.facing.facing;
      game.dog.base = MapPoint(x: start.x + f.x * 2.2, y: start.y + f.y * 2.2);

      await h.advance(tester, game, 20);

      expect(game.action.target?.id, ControlsGame.dogCandidateId);
      expect(game.action.contour.target, same(game.dog));

      game.pointerDown(1, Vector2(720, 304));
      await h.advance(tester, game, 100);
      game.pointerUp(1);
      expect(
        logger.debugs.map((c) => c.message),
        ['action=pet target=dog'],
      );
    });
  });

  group('what is out of the view', () {
    testWidgets('a dog far from the camera is not drawn, but it goes on', (
      tester,
    ) async {
      final game = await pump(tester);
      final dog = game.dog as AnimalActor;
      expect(dog.culled, isFalse);

      // Far from the player (and the camera): it has to come back.
      final start = game.player.base;
      dog.base = MapPoint(x: start.x + 14, y: start.y - 14);
      await h.advance(tester, game, 40, step: 20);
      expect(dog.culled, isTrue);
      expect(dog.shadow.visible, isFalse);

      final far = dog.base;
      await h.advance(tester, game, 1500, step: 50);

      expect(
        h.distance(dog.base, game.player.base),
        lessThan(h.distance(far, game.player.base)),
      );
    });
  });

  group('the background', () {
    testWidgets('holds the animations and goes on when it comes back', (
      tester,
    ) async {
      final game = await pump(tester);
      final dog = game.dog as AnimalActor;

      game.lifecycleStateChange(AppLifecycleState.paused);
      expect(dog.paused, isTrue);

      game.lifecycleStateChange(AppLifecycleState.resumed);
      expect(dog.paused, isFalse);
    });
  });

  group('the hens', () {
    // The values of assets/data/world_scenes.json.
    const wander = HenWanderRules(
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

    WorldSceneSetup sceneOf(int hens, {int seed = 7}) => WorldSceneSetup(
      scene: SceneSpec(id: 'mapa_grande', henCount: hens, seed: seed),
      hen: wander,
    );

    double between(MapPoint a, MapPoint b) => h.distance(a, b);

    testWidgets('are as many as the scene says, in the world', (tester) async {
      final game = await pump(tester, scene: sceneOf(10));

      expect(game.hens, hasLength(10));
      for (final hen in game.hens) {
        expect(hen.parent, game.world);
        expect(hen.shadow.parent, game.world);
      }
    });

    testWidgets('there are none without a scene, or without the art', (
      tester,
    ) async {
      final noScene = await pump(tester);
      expect(noScene.hens, isEmpty);

      final noArt = await pump(tester, withArt: false, scene: sceneOf(10));
      expect(noArt.hens, isEmpty);
    });

    testWidgets('stand on free ground, apart from each other, the player and '
        'the dog', (tester) async {
      final game = await pump(tester, scene: sceneOf(29));
      final grid = NavigationGrid.forMap(h.fixture.world, h.controls);
      final points = [
        for (final hen in game.hens) hen.base,
      ];

      expect(points, hasLength(29));
      for (var i = 0; i < points.length; i++) {
        expect(grid.isPointFree(points[i]), isTrue, reason: 'hen $i');
        expect(between(points[i], game.player.base), greaterThanOrEqualTo(0.5));
        expect(between(points[i], game.dog.base), greaterThanOrEqualTo(0.5));
        for (var j = i + 1; j < points.length; j++) {
          expect(between(points[i], points[j]), greaterThanOrEqualTo(0.5));
        }
      }
    });

    testWidgets('are always in the same place for the same seed', (
      tester,
    ) async {
      final first = await pump(tester, scene: sceneOf(10));
      final firstPoints = [for (final hen in first.hens) hen.base];
      final second = await pump(tester, scene: sceneOf(10));
      final other = await pump(tester, scene: sceneOf(10, seed: 8));

      expect([for (final hen in second.hens) hen.base], firstPoints);
      expect([for (final hen in other.hens) hen.base], isNot(firstPoints));
    });

    testWidgets('a number asked for before the game has loaded is kept', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final art = await loadFakeArt(tester);
      final game = ControlsGame(
        setup: h.setup,
        bundle: h.fixture.bundle,
        art: art,
        scene: sceneOf(10),
      );

      expect(await game.setHenCount(5), 0);
      await tester.runAsync(() async {
        await tester.pumpWidget(GameWidget(game: game));
        await game.toBeLoaded();
      });
      await tester.pump();

      expect(game.hens, hasLength(5));
    });

    testWidgets('the number changes while it is playing', (tester) async {
      final game = await pump(tester, scene: sceneOf(10));

      expect(await tester.runAsync(() => game.setHenCount(3)), 3);
      await h.advance(tester, game, 20);
      expect(game.hens, hasLength(3));
      expect(
        game.world.children.whereType<AnimalActor>().where(
          (a) => a.id == 'hen',
        ),
        hasLength(3),
      );

      await tester.runAsync(() => game.setHenCount(0));
      await h.advance(tester, game, 20);
      expect(game.hens, isEmpty);
    });

    testWidgets('a number out of range is a programming error', (tester) async {
      final game = await pump(tester, scene: sceneOf(1));

      await expectLater(game.setHenCount(30), throwsArgumentError);
      await expectLater(game.setHenCount(-1), throwsArgumentError);
    });

    testWidgets('without art there is no way to ask for hens', (tester) async {
      final game = await pump(tester, withArt: false);

      await expectLater(game.setHenCount(1), throwsStateError);
    });

    testWidgets('30 animals (29 hens and the dog) rest, walk and eat '
        'while the player runs', (tester) async {
      final game = await pump(tester, scene: sceneOf(29));
      final activities = <HenActivity>{};

      await run(
        tester,
        game,
        20000,
        onStep: () {
          for (final hen in game.hens) {
            activities.add(hen.brain.activity);
          }
        },
      );

      expect(activities, HenActivity.values.toSet());
      expect(game.hens, hasLength(29));
    });

    testWidgets('go on walking where the camera does not see them', (
      tester,
    ) async {
      final game = await pump(tester, scene: sceneOf(29));
      final before = [for (final hen in game.hens) hen.base];

      await h.advance(tester, game, 30000, step: 100);

      final out = game.hens.where((hen) => hen.culled).toList();
      expect(out, isNotEmpty);
      final moved = [
        for (var i = 0; i < game.hens.length; i++)
          if (game.hens[i].culled && game.hens[i].base != before[i]) i,
      ];
      expect(moved, isNotEmpty);
    });

    testWidgets('tied in height they are put in order, by x and then by tag', (
      tester,
    ) async {
      final game = await pump(tester, scene: sceneOf(2));
      final a = game.hens[0];
      final b = game.hens[1];
      // The same height step: x + y is the same; b is more to the left.
      a.base = const MapPoint(x: 20, y: 10);
      b.base = const MapPoint(x: 18, y: 12);

      await h.advance(tester, game, 20);

      expect(b.tieRank, lessThan(a.tieRank));
      expect(b.priority, lessThan(a.priority));
    });

    testWidgets('the background holds them, and they start resting when it '
        'comes back', (tester) async {
      final game = await pump(tester, scene: sceneOf(10));
      await h.advance(tester, game, 12000, step: 100);

      game.lifecycleStateChange(AppLifecycleState.paused);
      expect(game.hens.every((hen) => hen.paused), isTrue);

      game.lifecycleStateChange(AppLifecycleState.resumed);
      expect(game.hens.every((hen) => !hen.paused), isTrue);
      expect(
        game.hens.every((hen) => hen.brain.activity == HenActivity.rest),
        isTrue,
      );
    });
  });

  group('the data of the scene', () {
    const wander = HenWanderRules(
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
    const scene = WorldSceneSetup(
      scene: SceneSpec(id: 'mapa_grande', henCount: 10, seed: 7),
      hen: wander,
    );

    testWidgets('start empty and say what is in the scene after half a '
        'second', (tester) async {
      final game = await pump(tester, scene: scene);
      expect(game.stats.value, SceneStats.empty);

      await h.advance(tester, game, 600, step: 20);

      final stats = game.stats.value;
      expect(stats.total, 11);
      expect(stats.visible, inInclusiveRange(1, 11));
      expect(stats.fps, closeTo(50, 1));
      expect(stats.frameMillis, closeTo(20, 0.5));
    });

    testWidgets('count the memory of the atlases that are loaded', (
      tester,
    ) async {
      final art = await loadFakeArt(tester);
      final game = await h.pump(tester, art: art, scene: scene);

      await h.advance(tester, game, 600, step: 20);

      expect(game.stats.value.textureBytes, art.atlases.bytes);
      expect(art.atlases.bytes, greaterThan(0));
    });

    testWidgets('follow the number of hens', (tester) async {
      final game = await pump(tester, scene: scene);

      await tester.runAsync(() => game.setHenCount(25));
      await h.advance(tester, game, 600, step: 20);

      expect(game.stats.value.total, 26);
    });

    testWidgets('the dog alone, when there are no hens', (tester) async {
      final game = await pump(tester);

      await h.advance(tester, game, 600, step: 20);

      expect(game.stats.value.total, 1);
    });

    testWidgets('are not counted with the test dog', (tester) async {
      final game = await pump(tester, withArt: false);

      await h.advance(tester, game, 600, step: 20);

      expect(game.stats.value.total, 0);
      expect(game.stats.value.textureBytes, 0);
    });
  });

  group('the measure', () {
    const wander = HenWanderRules(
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
    const scene = WorldSceneSetup(
      scene: SceneSpec(id: 'mapa_grande', henCount: 10, seed: 7),
      hen: wander,
    );

    Future<ControlsGame> pumpMeasured(
      WidgetTester tester,
      FrameProbe probe,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final art = await loadFakeArt(tester);
      final game = ControlsGame(
        setup: h.setup,
        bundle: h.fixture.bundle,
        art: art,
        scene: scene,
        probe: probe,
      );
      await tester.runAsync(() async {
        await tester.pumpWidget(GameWidget(game: game));
        await game.toBeLoaded();
      });
      await tester.pump();
      return game;
    }

    Future<void> render(WidgetTester tester, ControlsGame game) =>
        tester.runAsync(() async {
          final recorder = ui.PictureRecorder();
          game.render(ui.Canvas(recorder));
          recorder.endRecording().dispose();
        });

    testWidgets('a scene of N animals is the dog and N - 1 hens, all near the '
        'player', (tester) async {
      final game = await pump(tester, scene: scene);

      for (final animals in [1, 10, 20, 30]) {
        final placed = await tester.runAsync(
          () => game.setMeasurementScene(animals),
        );
        await h.advance(tester, game, 20);

        expect(placed, animals, reason: '$animals');
        expect(game.hens, hasLength(animals - 1));
        for (final hen in game.hens) {
          expect(
            h.distance(hen.base, game.player.base),
            lessThanOrEqualTo(ControlsGame.measurementRadiusTiles),
          );
        }
      }
    });

    testWidgets('the animals of a scene do not overlap each other or the '
        'player and the dog', (tester) async {
      final game = await pump(tester, scene: scene);

      await tester.runAsync(() => game.setMeasurementScene(30));

      final points = [
        for (final hen in game.hens) hen.base,
        game.player.base,
        game.dog.base,
      ];
      for (var i = 0; i < points.length; i++) {
        for (var j = i + 1; j < points.length; j++) {
          expect(h.distance(points[i], points[j]), greaterThanOrEqualTo(0.5));
        }
      }
    });

    testWidgets('they are all in the view of the camera', (tester) async {
      final game = await pump(tester, scene: scene);

      await tester.runAsync(() => game.setMeasurementScene(30));
      await h.advance(tester, game, 600, step: 20);

      expect(game.stats.value.total, 30);
      expect(game.stats.value.visible, 30);
    });

    testWidgets('a scene is asked for between 1 and 30 animals', (
      tester,
    ) async {
      final game = await pump(tester, scene: scene);

      await expectLater(game.setMeasurementScene(0), throwsArgumentError);
      await expectLater(game.setMeasurementScene(31), throwsArgumentError);
    });

    testWidgets('the probe measures the logic and the drawing of the game', (
      tester,
    ) async {
      final probe = FrameProbe(
        clock: StopwatchMeasureClock(),
        warmup: const Duration(milliseconds: 100),
        capture: const Duration(milliseconds: 200),
        repetitions: 1,
      );
      final game = await pumpMeasured(tester, probe);
      probe.start(animals: 11);

      for (var i = 0; i < 40; i++) {
        await h.advance(tester, game, 20, step: 20);
        await render(tester, game);
      }

      expect(probe.status.phase, ProbePhase.done);
      final run = probe.report!.runs.single;
      expect(run.logic.count, greaterThan(5));
      expect(run.draw.count, greaterThan(5));
      expect(run.meanVisible, greaterThan(0));
      expect(probe.report!.animals, 11);
    });

    testWidgets('a game with no probe is not measured', (tester) async {
      final game = await pump(tester, scene: scene);

      await h.advance(tester, game, 100);
      await render(tester, game);

      expect(game.probe, isNull);
    });
  });
}
