import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/map_path.dart';
import 'package:querencia/features/controls/domain/usecases/find_path.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';
import 'package:querencia/features/map/domain/usecases/move_on_map.dart';
import 'package:querencia/game/controls/controls_game.dart';
import 'package:querencia/game/map/depth_priority.dart';

import '../../support/controls_game_harness.dart';

/// A path finder that counts how many times it is asked.
class _CountingFindPath extends FindPath {
  // The rules of the path finder are private, so they cannot be a super
  // parameter with their own name.
  // ignore: use_super_parameters
  _CountingFindPath(ControlsRules rules) : super(rules);

  int calls = 0;

  @override
  Future<Either<Failure, MapPath>> call(FindPathParams params) {
    calls++;
    return super.call(params);
  }
}

/// A use case that never moves anything.
class _FrozenMoveOnMap extends MoveOnMap {
  const _FrozenMoveOnMap();

  @override
  Future<Either<Failure, MapPoint>> call(MoveParams params) async =>
      right(params.from);
}

/// The test dog and the camera of the game of the controls, on the big map.
void main() {
  late ControlsGameHarness h;

  setUpAll(() async {
    h = await ControlsGameHarness.load();
  });

  const canvas = Size(800, 360);

  /// Gets the player to run to the right for [milliseconds], with a finger held
  /// in the zone of the joystick.
  Future<void> run(
    WidgetTester tester,
    ControlsGame game,
    int milliseconds, {
    double toX = 220,
    double toY = 250,
    void Function()? onStep,
    int step = 10,
  }) async {
    game.pointerDown(1, Vector2(200, 250));
    await h.advance(tester, game, 200);
    game.pointerMove(1, Vector2(toX, toY));
    await h.advance(tester, game, milliseconds, onStep: onStep, step: step);
  }

  group('the test dog', () {
    testWidgets('is on the map, with its base near the player', (tester) async {
      final game = await h.pump(tester);

      expect(game.dog.parent, isNotNull);
      final d = h.distance(game.dog.base, game.player.base);
      expect(d, inInclusiveRange(2, 3));
    });

    testWidgets('is ordered after the objects and the player', (tester) async {
      final game = await h.pump(tester);

      expect(
        game.dog.priority,
        depthPriority(
          base: game.dog.base,
          order: h.fixture.world.objects.length + 1,
        ),
      );
      expect(game.dog.order, game.player.order + 1);
    });

    testWidgets('stays where it is while the player is still', (tester) async {
      final game = await h.pump(tester);
      final before = game.dog.base;

      await h.advance(tester, game, 3000, step: 50);

      expect(game.dog.base, before);
    });

    testWidgets('does not ask for any path while it is where it should be', (
      tester,
    ) async {
      final counting = _CountingFindPath(h.controls);
      final game = await h.pump(tester, findPath: counting);

      await h.advance(tester, game, 3000, step: 50);

      expect(counting.calls, 0);
    });

    testWidgets('follows the player and stops between 2 and 3 tiles of it', (
      tester,
    ) async {
      final game = await h.pump(tester);

      await game.tapToGo(h.tile(game, 1300, 450));
      await h.walkRoute(tester, game);
      await h.advance(tester, game, 3000, step: 50);

      final d = h.distance(game.dog.base, game.player.base);
      expect(d, inInclusiveRange(1.95, 3.05));
    });

    testWidgets('goes to the player when it is far, and stops at 2.5', (
      tester,
    ) async {
      final game = await h.pump(tester);
      game.player.base = h.tile(game, 1500, 450);
      await h.advance(tester, game, 10);
      expect(h.distance(game.dog.base, game.player.base), greaterThan(3));

      await h.advance(tester, game, 6000, step: 50);

      final d = h.distance(game.dog.base, game.player.base);
      expect(d, inInclusiveRange(2, 3));
    });

    testWidgets('does not ask for a path more than once every half second', (
      tester,
    ) async {
      final counting = _CountingFindPath(h.controls);
      final game = await h.pump(tester, findPath: counting);
      game.player.base = h.tile(game, 1500, 450);

      await h.advance(tester, game, 2000, step: 20);

      // Half a second between two of them: at most 5 in two seconds.
      expect(counting.calls, inInclusiveRange(1, 5));
    });

    testWidgets('a dog that cannot move is not sent every frame', (
      tester,
    ) async {
      final counting = _CountingFindPath(h.controls);
      final game = await h.pump(
        tester,
        moveOnMap: const _FrozenMoveOnMap(),
        findPath: counting,
      );
      game.player.base = h.tile(game, 1500, 450);

      await h.advance(tester, game, 2000, step: 20);

      expect(counting.calls, lessThanOrEqualTo(5));
    });

    testWidgets('is faster than the player running, so it always catches up', (
      tester,
    ) async {
      final game = await h.pump(tester);

      await run(tester, game, 4000, step: 20);
      game.pointerUp(1);
      await h.advance(tester, game, 3000, step: 50);

      final d = h.distance(game.dog.base, game.player.base);
      expect(d, inInclusiveRange(1.95, 3.05));
    });

    testWidgets('never goes through a zone nor leaves the walkable zone', (
      tester,
    ) async {
      final game = await h.pump(tester);
      const resolver = CollisionResolver();
      final zone = h.fixture.world.walkable!.screenRect;

      await game.tapToGo(h.tile(game, 3500, 400));
      await h.walkRoute(
        tester,
        game,
        onStep: () {
          expect(
            resolver.overlaps(
              game.dog.base,
              h.fixture.rules.testObjectRadius,
              h.fixture.world.blockedZones,
            ),
            isFalse,
          );
          expect(zone.contains(h.dogOnScreen(game)), isTrue);
        },
      );
    });

    testWidgets('goes round the barrier after the player', (tester) async {
      final game = await h.pump(tester);

      await game.tapToGo(h.tile(game, 3500, 400));
      await h.walkRoute(tester, game);
      await h.advance(tester, game, 6000, step: 50);

      // It has crossed to the other side of the barrier at x = 3000.
      expect(h.dogOnScreen(game).x, greaterThan(3096));
    });

    testWidgets('the player is not hindered by the dog', (tester) async {
      final game = await h.pump(tester);
      final before = h.playerOnScreen(game);

      await run(tester, game, 500);

      final after = h.playerOnScreen(game);
      expect(after.x - before.x, closeTo(250.425 * 0.5, 3));
    });

    testWidgets('stops when the app goes to the background', (tester) async {
      final game = await h.pump(tester);
      game.player.base = h.tile(game, 1500, 450);
      await h.advance(tester, game, 200);

      game.lifecycleStateChange(AppLifecycleState.paused);
      await h.settle(tester, game);
      final stopped = game.dog.base;
      // The engine is paused, so the frames that come do not update the game.
      expect(game.paused, isTrue);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await h.settle(tester, game);

      expect(game.dog.base, stopped);
    });
  });

  group('the camera', () {
    testWidgets('is on the point of the player and the dog when it opens', (
      tester,
    ) async {
      final game = await h.pump(tester);

      final player = h.playerOnScreen(game);
      final dog = h.dogOnScreen(game);
      final centre = h.cameraCentre(game);
      // 75 % the player and 25 % the dog, with no run from anywhere else.
      expect(centre.x, closeTo(player.x * 0.75 + dog.x * 0.25, 1e-3));
      expect(centre.y, closeTo(player.y * 0.75 + dog.y * 0.25, 1e-3));
    });

    testWidgets('has the zoom of the rules', (tester) async {
      final game = await h.pump(tester);

      expect(game.camera.viewfinder.zoom, closeTo(h.camera.zoom, 1e-6));
    });

    testWidgets('does not move while the player and the dog are still', (
      tester,
    ) async {
      final game = await h.pump(tester);
      final before = h.cameraCentre(game).clone();

      await h.advance(tester, game, 2000, step: 50);

      expect(h.cameraCentre(game).x, closeTo(before.x, 1e-6));
      expect(h.cameraCentre(game).y, closeTo(before.y, 1e-6));
    });

    testWidgets('lags behind the player that runs and then catches up', (
      tester,
    ) async {
      final game = await h.pump(tester);
      final start = h.cameraCentre(game).clone();

      await run(tester, game, 600);
      // It has gone right, but less than the player and behind its point.
      final player = h.playerOnScreen(game);
      final dog = h.dogOnScreen(game);
      final target = player.x * 0.75 + dog.x * 0.25;
      expect(h.cameraCentre(game).x, greaterThan(start.x));
      expect(h.cameraCentre(game).x, lessThan(target));

      game.pointerUp(1);
      await h.advance(tester, game, 2500, step: 50);

      final player2 = h.playerOnScreen(game);
      final dog2 = h.dogOnScreen(game);
      expect(
        h.cameraCentre(game).x,
        closeTo(player2.x * 0.75 + dog2.x * 0.25, 1),
      );
    });

    testWidgets('has the player and the dog in the central zone while it '
        'is not at a limit, even running', (tester) async {
      final game = await h.pump(tester);

      await run(
        tester,
        game,
        4000,
        onStep: () {
          final centre = h.cameraCentre(game);
          final player = h.playerOnScreen(game);
          final dog = h.dogOnScreen(game);
          // A zone of half the canvas: 200 dp from the centre in width and
          // 90 dp in height.
          expect((player.x - centre.x).abs(), lessThanOrEqualTo(200 + 1e-3));
          expect((dog.x - centre.x).abs(), lessThanOrEqualTo(200 + 1e-3));
          expect((player.y - centre.y).abs(), lessThanOrEqualTo(90 + 1e-3));
          expect((dog.y - centre.y).abs(), lessThanOrEqualTo(90 + 1e-3));
        },
        step: 20,
      );
    });

    for (final (name, x, y) in const [
      ('left', 200.0, 550.0),
      ('right', 5990.0, 550.0),
      ('top', 3200.0, 200.0),
      ('bottom', 3200.0, 990.0),
      ('top left', 200.0, 200.0),
      ('top right', 5990.0, 200.0),
      ('bottom left', 200.0, 990.0),
      ('bottom right', 5990.0, 990.0),
    ]) {
      testWidgets('never shows beyond the map at the $name of the zone', (
        tester,
      ) async {
        final game = await h.pump(tester);
        game.player.base = h.tile(game, x, y);
        game.dog.base = h.tile(game, x - 40, y - 20);
        await h.advance(tester, game, 2000, step: 50);

        final centre = h.cameraCentre(game);
        final half = h.cameraHalf(game, canvas);
        // The limit of the camera is the drawing of the map (6208 × 1184)
        // without its zigzag edge, which is not ground in every place: half
        // a tile at the sides and half a row above and below.
        expect(centre.x - half.x, greaterThanOrEqualTo(64 - 1e-6));
        expect(centre.y - half.y, greaterThanOrEqualTo(32 - 1e-6));
        expect(centre.x + half.x, lessThanOrEqualTo(6144 + 1e-6));
        expect(centre.y + half.y, lessThanOrEqualTo(1152 + 1e-6));

        // And the player is whole in view, also at the limit.
        final player = h.playerOnScreen(game);
        expect((player.x - centre.x).abs(), lessThan(half.x));
        expect((player.y - centre.y).abs(), lessThan(half.y));
      });
    }

    testWidgets('stops at the side while the player goes on until the end of '
        'the zone', (tester) async {
      final game = await h.pump(tester);
      game.player.base = h.tile(game, 5600, 550);
      game.dog.base = h.tile(game, 5560, 530);
      await h.advance(tester, game, 500);

      await run(tester, game, 4000, step: 20);

      final centre = h.cameraCentre(game);
      final half = h.cameraHalf(game, canvas);
      expect(centre.x + half.x, lessThanOrEqualTo(6144 + 1e-6));
      expect(centre.x + half.x, closeTo(6144, 1e-3));
    });

    testWidgets('keeps the limits when the canvas changes', (tester) async {
      final game = await h.pump(tester);
      game.player.base = h.tile(game, 5990, 550);
      game.dog.base = h.tile(game, 5950, 530);
      await h.advance(tester, game, 2000, step: 50);

      tester.view.physicalSize = const Size(840, 360);
      await tester.pump();

      final centre = h.cameraCentre(game);
      final half = h.cameraHalf(game, const Size(840, 360));
      expect(centre.x + half.x, lessThanOrEqualTo(6144 + 1e-6));
      expect(centre.x - half.x, greaterThanOrEqualTo(-1e-6));
    });

    testWidgets('shows more of the map and not bigger things when the canvas '
        'is wider', (tester) async {
      final game = await h.pump(tester);
      final zoom = game.camera.viewfinder.zoom;

      tester.view.physicalSize = const Size(840, 360);
      await tester.pump();

      expect(game.camera.viewfinder.zoom, zoom);
    });

    testWidgets('is on the player and the dog again at the next frame after '
        'they are put somewhere else', (tester) async {
      final game = await h.pump(tester);
      // The dog is put at 2.5 tiles of the player, where it stays: 160 px to
      // the right and 80 down on the screen.
      game.player.base = h.tile(game, 3200, 600);
      game.dog.base = h.tile(game, 3360, 680);

      await h.advance(tester, game, 1500, step: 50);

      final centre = h.cameraCentre(game);
      expect(centre.x, closeTo(3200 * 0.75 + 3360 * 0.25, 1));
      expect(centre.y, closeTo(600 * 0.75 + 680 * 0.25, 1));
    });
  });
}
