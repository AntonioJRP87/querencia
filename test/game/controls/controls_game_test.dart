import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/entities/movement_state.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';
import 'package:querencia/features/map/domain/usecases/move_on_map.dart';
import 'package:querencia/game/controls/controls_game.dart';

import '../../support/controls_files_check.dart';
import '../../support/fake_app_logger.dart';
import '../../support/map_files_check.dart';
import '../../support/map_world_fixture.dart';

/// A use case that never moves anything, to see what the game does when the
/// player does not make progress.
class _FrozenMoveOnMap extends MoveOnMap {
  const _FrozenMoveOnMap();

  @override
  Future<Either<Failure, MapPoint>> call(MoveParams params) async =>
      right(params.from);
}

/// The game of the controls, on the big map, with fingers simulated by hand:
/// the time goes by only when the test says so, in steps of its own, and every
/// step waits for the moves of the game to finish.
void main() {
  late MapWorldFixture fixture;
  late ControlsRules controls;
  late CameraRules camera;
  late ActionRules action;
  late ControlsSetup setup;

  setUpAll(() async {
    fixture = await MapWorldFixture.load(fileName: bigMapFile);
    controls = await readControlsRules();
    camera = await readCameraRules();
    action = await readActionRules();
    setup = ControlsSetup(
      map: fixture.world,
      controls: controls,
      camera: camera,
      action: action,
    );
  });

  Future<ControlsGame> pumpGame(
    WidgetTester tester, {
    ControlsSetup? with_,
    MoveOnMap moveOnMap = const MoveOnMap(),
    FakeAppLogger? logger,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final game = ControlsGame(
      setup: with_ ?? setup,
      bundle: fixture.bundle,
      moveOnMap: moveOnMap,
      logger: logger,
    );
    await tester.runAsync(() async {
      await tester.pumpWidget(GameWidget(game: game));
      await game.toBeLoaded();
    });
    await tester.pump();
    return game;
  }

  /// Lets [milliseconds] go by in steps of [step], with the moves of the game
  /// finished before each next step.
  Future<void> advance(
    WidgetTester tester,
    ControlsGame game,
    int milliseconds, {
    int step = 10,
    void Function()? onStep,
  }) => tester.runAsync(() async {
    var left = milliseconds;
    while (left > 0) {
      final next = math.min(step, left);
      game.update(next / 1000);
      await game.settled();
      onStep?.call();
      left -= next;
    }
  });

  /// Lets the game go on until its route is over, or [limit] milliseconds.
  Future<int> walkRoute(
    WidgetTester tester,
    ControlsGame game, {
    int limit = 30000,
    int step = 50,
    void Function()? onStep,
  }) async {
    var spent = 0;
    while (game.hasRoute && spent < limit) {
      await advance(tester, game, step, step: step, onStep: onStep);
      spent += step;
    }
    return spent;
  }

  Future<void> settle(WidgetTester tester, ControlsGame game) =>
      tester.runAsync(game.settled);

  ScreenPoint screenOf(ControlsGame game) =>
      game.projection.toScreen(game.player.base);

  MapPoint tile(ControlsGame game, double x, double y) =>
      game.projection.toMap(ScreenPoint(x: x, y: y));

  /// Where a point of the map is on the canvas now.
  Vector2 canvasOf(ControlsGame game, MapPoint point) {
    final screen = game.projection.toScreen(point);
    return game.camera.localToGlobal(Vector2(screen.x, screen.y));
  }

  /// The point of the map under a position of the canvas now.
  MapPoint mapUnder(ControlsGame game, Vector2 canvas) {
    final world = game.camera.globalToLocal(canvas);
    return game.projection.toMap(ScreenPoint(x: world.x, y: world.y));
  }

  double distance(MapPoint a, MapPoint b) =>
      math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

  /// A short tap at [canvas]: the finger goes down and up before 200 ms. It
  /// gives the point of the map that was under the finger when it was lifted,
  /// which is not the one at the start if the player was walking (the camera
  /// follows it).
  Future<MapPoint> tap(
    WidgetTester tester,
    ControlsGame game,
    Vector2 canvas, {
    int id = 1,
    int milliseconds = 100,
  }) async {
    game.pointerDown(id, canvas);
    await advance(tester, game, milliseconds);
    final touched = mapUnder(game, canvas);
    game.pointerUp(id);
    await settle(tester, game);
    return touched;
  }

  const walkPixelsPerSecond = 114.48; // 1.6 axes of a tile of 71.55 px.
  const runPixelsPerSecond = 250.425; // 3.5 axes of a tile of 71.55 px.

  group('the game', () {
    testWidgets('starts with the player at the start of the map', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      expect(game.player.base, fixture.world.start);
      expect(game.hasRoute, isFalse);
      expect(game.marker.isShown, isFalse);
      expect(game.movementState, MovementState.idle);
    });

    testWidgets('has the joystick at rest in the corner of the left side', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      expect(game.joystick.isShown, isFalse);
      expect(game.joystickSide, JoystickSide.left);
      expect(game.joystick.position.x, 96);
      expect(game.joystick.position.y, 288);
      expect(game.joystick.opacity, 0.4);
    });

    testWidgets('shows the ground, the objects and the player of the map', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      expect(game.objectComponents, hasLength(fixture.world.objects.length));
      expect(game.ground.size.x, 6208);
      expect(game.player.parent, isNotNull);
    });

    testWidgets('has the camera near the player, with the zoom of the rules', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      // The camera is on a point between the player and the dog, three
      // quarters of the way to the player; the dog is 2.5 tiles away.
      expect(game.camera.viewfinder.zoom, closeTo(camera.zoom, 1e-6));
      expect(
        (game.camera.viewfinder.position.x - game.player.position.x).abs(),
        lessThan(80),
      );
      expect(
        (game.camera.viewfinder.position.y - game.player.position.y).abs(),
        lessThan(40),
      );
    });

    testWidgets('does not drag the test object with the finger', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      // The drag with the finger is only for the map of 12 × 12.
      expect(game, isNot(isA<DragCallbacks>()));
    });
  });

  group('the joystick', () {
    testWidgets('does not appear before 200 ms', (tester) async {
      final game = await pumpGame(tester);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 190);

      expect(game.joystick.isShown, isFalse);
    });

    testWidgets('appears at 200 ms, where the finger went down', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);

      expect(game.joystick.isShown, isTrue);
      expect(game.joystick.position.x, 200);
      expect(game.joystick.position.y, 250);
      expect(game.joystick.opacity, 1);
    });

    testWidgets('appears at once when the finger is dragged 9 dp', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 50);
      game.pointerMove(1, Vector2(209, 250));

      expect(game.joystick.isShown, isTrue);
      expect(game.joystick.position.x, 200);
    });

    testWidgets('moves the player in the direction of the finger, walking', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      final before = screenOf(game);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);
      game.pointerMove(1, Vector2(212, 250));
      await advance(tester, game, 500);

      final after = screenOf(game);
      expect(game.movementState, MovementState.walking);
      expect(after.x - before.x, closeTo(walkPixelsPerSecond * 0.5, 2));
      expect(after.y - before.y, closeTo(0, 1));
    });

    testWidgets('runs from half of the tilt, which is faster', (tester) async {
      final game = await pumpGame(tester);
      final before = screenOf(game);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);
      game.pointerMove(1, Vector2(220, 250));
      await advance(tester, game, 500);

      final after = screenOf(game);
      expect(game.movementState, MovementState.running);
      expect(after.x - before.x, closeTo(runPixelsPerSecond * 0.5, 3));
    });

    testWidgets('is as fast down the screen as it is to the right', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      final before = screenOf(game);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);
      game.pointerMove(1, Vector2(200, 270));
      await advance(tester, game, 500);

      final after = screenOf(game);
      expect(after.y - before.y, closeTo(runPixelsPerSecond * 0.5, 3));
      expect(after.x - before.x, closeTo(0, 1));
    });

    testWidgets('does not move the player while it is held still', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      final before = game.player.base;

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 800);

      expect(game.joystick.isShown, isTrue);
      expect(game.player.base, before);
      expect(game.movementState, MovementState.idle);
    });

    testWidgets('stops the player and goes back to rest when it is let go', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);
      game.pointerMove(1, Vector2(220, 250));
      await advance(tester, game, 200);
      game.pointerUp(1);
      final stopped = game.player.base;
      await advance(tester, game, 300);

      expect(game.joystick.isShown, isFalse);
      expect(game.joystick.position.x, 96);
      expect(game.joystick.opacity, 0.4);
      expect(game.player.base, stopped);
      expect(game.movementState, MovementState.idle);
    });

    testWidgets('keeps being the joystick when the finger leaves its zone', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);
      game.pointerMove(1, Vector2(700, 20));
      await advance(tester, game, 100);

      expect(game.joystick.isShown, isTrue);
      expect(game.joystick.reading.tilt, 1);
    });

    testWidgets('does not appear for a finger outside its zone', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      game.pointerDown(1, Vector2(600, 100));
      await advance(tester, game, 600);

      expect(game.joystick.isShown, isFalse);
      expect(game.hasRoute, isFalse);
    });

    testWidgets('is only in the lower half of its side', (tester) async {
      final game = await pumpGame(tester);

      game.pointerDown(1, Vector2(200, 100));
      await advance(tester, game, 600);

      expect(game.joystick.isShown, isFalse);
    });

    testWidgets('on the right it appears in the right half and not the left', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      game.joystickSide = JoystickSide.right;
      expect(game.joystick.position.x, 704);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 600);
      expect(game.joystick.isShown, isFalse);
      game.pointerUp(1);
      await settle(tester, game);

      game.pointerDown(2, Vector2(600, 250));
      await advance(tester, game, 200);
      expect(game.joystick.isShown, isTrue);
      expect(game.joystick.position.x, 600);
    });

    testWidgets('keeps the whole base inside the safe zone when the finger '
        'goes down at an edge', (tester) async {
      final game = await pumpGame(tester);

      game.pointerDown(1, Vector2(5, 355));
      await advance(tester, game, 200);

      expect(game.joystick.position.x, 88);
      expect(game.joystick.position.y, 296);
    });
  });

  group('the player on the map', () {
    testWidgets('does not leave the walkable zone, however long it goes', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);
      game.pointerMove(1, Vector2(160, 250));
      await advance(tester, game, 5000, step: 50);

      expect(
        fixture.world.walkable!.screenRect.contains(screenOf(game)),
        isTrue,
      );
      // It went until it could go no further: the left side of the zone.
      expect(screenOf(game).x, lessThan(200));
    });

    testWidgets('does not go through the house, even running at it', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      const resolver = CollisionResolver();
      game.player.base = tile(game, 1250, 650);
      await advance(tester, game, 10);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);
      game.pointerMove(1, Vector2(232, 250));
      await advance(
        tester,
        game,
        3000,
        step: 20,
        onStep: () {
          expect(
            resolver.overlaps(
              game.player.base,
              fixture.rules.testObjectRadius,
              fixture.world.blockedZones,
            ),
            isFalse,
          );
        },
      );

      // It is beside the house, not in it.
      expect(screenOf(game).x, lessThan(1500));
    });
  });

  group('tap to go', () {
    testWidgets(
      'a short tap of 199 ms and 8 dp takes the player to the point',
      (tester) async {
        final game = await pumpGame(tester);
        final target = mapUnder(game, Vector2(500, 100));

        game.pointerDown(1, Vector2(500, 100));
        await advance(tester, game, 199);
        game
          ..pointerMove(1, Vector2(508, 100))
          ..pointerUp(1);
        await settle(tester, game);

        expect(game.joystick.isShown, isFalse);
        expect(game.hasRoute, isTrue);
        expect(game.marker.isShown, isTrue);
        expect(game.marker.destination, target);

        await walkRoute(tester, game);

        expect(game.hasRoute, isFalse);
        expect(distance(game.player.base, target), lessThan(1e-6));
      },
    );

    testWidgets('puts the marker on the destination while it walks and takes '
        'it away on arriving', (tester) async {
      final game = await pumpGame(tester);
      final target = mapUnder(game, Vector2(500, 100));

      await tap(tester, game, Vector2(500, 100));
      final expected = game.projection.toScreen(target);

      expect(game.marker.isShown, isTrue);
      expect(game.marker.position.x, closeTo(expected.x, 1e-6));
      expect(game.marker.position.y, closeTo(expected.y, 1e-6));
      expect(game.movementState, MovementState.idle);

      await advance(tester, game, 100);
      expect(game.movementState, MovementState.walking);
      expect(game.marker.isShown, isTrue);

      await walkRoute(tester, game);
      expect(game.marker.isShown, isFalse);
      expect(game.movementState, MovementState.idle);
    });

    testWidgets('a short tap in the zone of the joystick is a tap to go and '
        'not a joystick', (tester) async {
      final game = await pumpGame(tester);

      await tap(tester, game, Vector2(200, 250), milliseconds: 150);

      expect(game.joystick.isShown, isFalse);
      expect(game.hasRoute, isTrue);
    });

    testWidgets('a finger that stays 200 ms in the zone is the joystick, not '
        'a tap', (tester) async {
      final game = await pumpGame(tester);

      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);
      game.pointerUp(1);
      await settle(tester, game);

      expect(game.hasRoute, isFalse);
      expect(game.marker.isShown, isFalse);
    });

    testWidgets('a touch on the point where the player is does nothing', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      await game.tapToGo(game.player.base);

      expect(game.hasRoute, isFalse);
      expect(game.marker.isShown, isFalse);
    });

    testWidgets(
      'a second tap takes the route and the marker to the new place',
      (tester) async {
        final game = await pumpGame(tester);
        final first = await tap(tester, game, Vector2(600, 90));
        expect(game.marker.destination, first);

        await advance(tester, game, 200);
        final second = await tap(tester, game, Vector2(300, 120), id: 2);

        expect(game.marker.destination, second);
        expect(game.marker.destination, isNot(first));
        expect(game.marker.isShown, isTrue);

        await walkRoute(tester, game);
        expect(distance(game.player.base, second), lessThan(1e-6));
      },
    );

    testWidgets('the joystick cancels the route and the marker in the same '
        'frame', (tester) async {
      final game = await pumpGame(tester);
      await tap(tester, game, Vector2(700, 60));
      await advance(tester, game, 100);
      expect(game.hasRoute, isTrue);

      game.pointerDown(2, Vector2(200, 250));
      var frames = 0;
      while (!game.joystick.isShown && frames < 100) {
        await advance(tester, game, 10);
        frames++;
        if (!game.joystick.isShown) {
          // Until the joystick appears the route goes on.
          expect(game.hasRoute, isTrue);
          expect(game.marker.isShown, isTrue);
        }
      }

      expect(game.joystick.isShown, isTrue);
      expect(game.hasRoute, isFalse);
      expect(game.marker.isShown, isFalse);
    });

    testWidgets('goes round a barrier by its open end, and never through a '
        'zone', (tester) async {
      final game = await pumpGame(tester);
      const resolver = CollisionResolver();
      final target = tile(game, 3500, 400);
      var closest = double.infinity;

      await game.tapToGo(target);
      expect(game.hasRoute, isTrue);
      await walkRoute(
        tester,
        game,
        onStep: () {
          expect(
            resolver.overlaps(
              game.player.base,
              fixture.rules.testObjectRadius,
              fixture.world.blockedZones,
            ),
            isFalse,
          );
          closest = math.min(closest, distance(game.player.base, target));
        },
      );

      expect(game.hasRoute, isFalse);
      expect(distance(game.player.base, target), lessThan(1e-6));
    });

    test('fingers that come before the game is loaded are ignored', () {
      final game = ControlsGame(setup: setup, bundle: fixture.bundle);

      // Nothing is ready yet (no player, no joystick, no size): a finger on
      // the loading screen must not fail.
      expect(() {
        game
          ..pointerDown(1, Vector2(600, 90))
          ..pointerMove(1, Vector2(700, 200))
          ..pointerUp(1)
          ..pointerCancel();
      }, returnsNormally);
      expect(game.hasRoute, isFalse);
    });

    testWidgets('a touch outside the map is ignored', (tester) async {
      final logger = FakeAppLogger();
      final withLog = await pumpGame(tester, logger: logger);

      await withLog.tapToGo(tile(withLog, -200, 600));

      expect(withLog.hasRoute, isFalse);
      expect(withLog.marker.isShown, isFalse);
      expect(logger.errors, isEmpty);
    });

    testWidgets(
      'a touch outside the map does not stop the route that goes on',
      (tester) async {
        final game = await pumpGame(tester);
        await tap(tester, game, Vector2(600, 90));
        final destination = game.marker.destination;

        await game.tapToGo(tile(game, -200, 600));

        expect(game.hasRoute, isTrue);
        expect(game.marker.destination, destination);
      },
    );

    testWidgets('a touch in the border goes to the nearest place inside the '
        'zone', (tester) async {
      final game = await pumpGame(tester);

      await game.tapToGo(tile(game, 60, 600));

      expect(game.hasRoute, isTrue);
      final zone = fixture.world.walkable!.screenRect;
      expect(
        zone.contains(game.projection.toScreen(game.marker.destination!)),
        isTrue,
      );
    });

    testWidgets('with no way there is no marker and the reason is recorded', (
      tester,
    ) async {
      final logger = FakeAppLogger();
      final start = fixture.world.start!;
      // A zone of 4 × 4 tiles round the start: the player cannot go anywhere.
      final cage = CollisionShape(
        points: [
          MapPoint(x: start.x - 2, y: start.y - 2),
          MapPoint(x: start.x + 2, y: start.y - 2),
          MapPoint(x: start.x + 2, y: start.y + 2),
          MapPoint(x: start.x - 2, y: start.y + 2),
        ],
      );
      final game = await pumpGame(
        tester,
        with_: setup.copyWith(
          map: fixture.world.copyWith(
            collisions: [...fixture.world.collisions, cage],
          ),
        ),
        logger: logger,
      );

      await game.tapToGo(tile(game, 1000, 600));

      expect(game.hasRoute, isFalse);
      expect(game.marker.isShown, isFalse);
      expect(logger.calls, hasLength(1));
      expect(logger.calls.single.message, contains('path'));
    });

    testWidgets('gives up a route where the player makes no progress, and '
        'says so', (tester) async {
      final logger = FakeAppLogger();
      final game = await pumpGame(
        tester,
        moveOnMap: const _FrozenMoveOnMap(),
        logger: logger,
      );

      await game.tapToGo(tile(game, 800, 450));
      expect(game.hasRoute, isTrue);

      await advance(tester, game, 400);
      expect(game.hasRoute, isTrue);
      await advance(tester, game, 400);

      expect(game.hasRoute, isFalse);
      expect(game.marker.isShown, isFalse);
      expect(logger.errors, hasLength(1));
    });

    testWidgets('a touch on an object goes beside its base, not to the point '
        'that was touched', (tester) async {
      final game = await pumpGame(tester);
      game.player.base = tile(game, 1250, 650);
      await advance(tester, game, 10);
      final house = game.objectComponents
          .firstWhere((c) => c.object.name == 'casa')
          .object
          .base;
      // High up in the image of the house, on the ground behind it.
      final canvas = canvasOf(game, tile(game, 1500, 560));
      final touched = mapUnder(game, canvas);

      await tap(tester, game, canvas);

      final destination = game.marker.destination!;
      expect(game.hasRoute, isTrue);
      expect(distance(destination, house), lessThan(0.7));
      expect(distance(destination, touched), greaterThan(1));
    });

    testWidgets('a touch on empty ground, with no object, goes to the point', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      final canvas = Vector2(450, 130);
      final touched = mapUnder(game, canvas);

      await tap(tester, game, canvas);

      expect(game.marker.destination, touched);
    });
  });

  group('the fingers', () {
    testWidgets('a second finger is ignored while the first is the joystick', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);

      game
        ..pointerDown(2, Vector2(600, 100))
        ..pointerUp(2);
      await settle(tester, game);

      expect(game.joystick.isShown, isTrue);
      expect(game.hasRoute, isFalse);
      expect(game.marker.isShown, isFalse);
    });

    testWidgets('a second finger is ignored while the first is deciding', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      game.pointerDown(1, Vector2(450, 130));
      await advance(tester, game, 50);

      game
        ..pointerDown(2, Vector2(300, 100))
        ..pointerUp(2);
      await settle(tester, game);
      expect(game.hasRoute, isFalse);

      game.pointerUp(1);
      await settle(tester, game);
      expect(game.hasRoute, isTrue);
    });

    testWidgets('lifting a finger that never went down does nothing', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      game
        ..pointerUp(9)
        ..pointerMove(9, Vector2(10, 10));
      await settle(tester, game);

      expect(game.hasRoute, isFalse);
      expect(game.joystick.isShown, isFalse);
    });

    testWidgets('cancelling the touch lets the joystick go', (tester) async {
      final game = await pumpGame(tester);
      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);
      game.pointerMove(1, Vector2(220, 250));
      await advance(tester, game, 100);

      game.pointerCancel();
      final stopped = game.player.base;
      await advance(tester, game, 200);

      expect(game.joystick.isShown, isFalse);
      expect(game.player.base, stopped);
      expect(game.movementState, MovementState.idle);
    });
  });

  group('when the app goes to the background', () {
    testWidgets('the player stops, with no route and no marker', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      await tap(tester, game, Vector2(700, 60));
      await advance(tester, game, 100);
      expect(game.hasRoute, isTrue);

      game.lifecycleStateChange(AppLifecycleState.paused);
      final stopped = game.player.base;
      await advance(tester, game, 300);

      expect(game.hasRoute, isFalse);
      expect(game.marker.isShown, isFalse);
      expect(game.player.base, stopped);
      expect(game.movementState, MovementState.idle);
    });

    testWidgets('the joystick goes back to rest and the finger is forgotten', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      game.pointerDown(1, Vector2(200, 250));
      await advance(tester, game, 200);
      game.pointerMove(1, Vector2(220, 250));
      await advance(tester, game, 100);

      game.lifecycleStateChange(AppLifecycleState.paused);
      final stopped = game.player.base;
      await advance(tester, game, 200);

      expect(game.joystick.isShown, isFalse);
      expect(game.player.base, stopped);

      // The classifier is free: the next touch is a tap like any other.
      await tap(tester, game, Vector2(450, 130), id: 2);
      expect(game.hasRoute, isTrue);
    });
  });

  group('the canvas', () {
    testWidgets('changes: the joystick at rest goes to its corner', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      game.joystickSide = JoystickSide.right;
      expect(game.joystick.position.x, 704);

      tester.view.physicalSize = const Size(840, 360);
      await tester.pump();

      expect(game.joystick.position.x, 744);
    });
  });
}
