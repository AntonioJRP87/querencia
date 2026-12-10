import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/game/art/animal_actor.dart';
import 'package:querencia/game/controls/components/dog_test_component.dart';
import 'package:querencia/game/controls/controls_game.dart';
import 'package:querencia/game/map/depth_priority.dart';

import '../../support/controls_game_harness.dart';
import '../../support/fake_animal_art.dart';
import '../../support/fake_app_logger.dart';

/// The real dog in the game of the controls (spec 008, RF-6, 8, 9, 16): the
/// art is given to the game and the dog keeps what the specs 004 and 005 say.
void main() {
  late ControlsGameHarness h;
  late FakeAppLogger logger;

  setUpAll(() async {
    h = await ControlsGameHarness.load();
  });

  setUp(() => logger = FakeAppLogger());

  Future<ControlsGame> pump(WidgetTester tester, {bool withArt = true}) async {
    final art = withArt ? await loadFakeArt(tester) : null;
    return h.pump(tester, logger: logger, art: art);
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
}
