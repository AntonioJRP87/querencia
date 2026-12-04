import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/controls/domain/entities/action_candidate.dart';
import 'package:querencia/features/controls/domain/entities/footprint.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/usecases/move_on_map.dart';
import 'package:querencia/game/controls/controls_game.dart';

import '../../support/controls_game_harness.dart';
import '../../support/fake_app_logger.dart';

void main() {
  late ControlsGameHarness h;
  late FakeAppLogger logger;

  setUpAll(() async => h = await ControlsGameHarness.load());
  setUp(() => logger = FakeAppLogger());

  // The canvas is 800 x 360 with 32 dp at the sides and 8 dp above and below:
  // with the joystick on the left, the hole is (672, 256) to (768, 352).
  final inHole = Vector2(720, 304);
  final nearHoleEdge = Vector2(672, 256);
  final outHole = Vector2(400, 100);

  /// The game, with the dog behind the player: at the start it sits on the
  /// edge of what the player looks at, and these tests are not about it.
  Future<ControlsGame> pump(
    WidgetTester tester, {
    JoystickSide side = JoystickSide.left,
    Map<String, String> texts = const {},
    Size size = const Size(800, 360),
  }) async {
    final game = await h.pump(
      tester,
      logger: logger,
      side: side,
      actionTexts: texts,
      size: size,
    );
    final f = game.facing.facing;
    game.dog.base = MapPoint(
      x: game.player.base.x - f.x * 2.5,
      y: game.player.base.y - f.y * 2.5,
    );
    return game;
  }

  List<String> debugs() => logger.debugs.map((c) => c.message).toList();

  ActionCandidate houseCandidate(ControlsGame game) {
    final house = game.objectComponents
        .firstWhere((c) => c.object.name == 'casa')
        .object;
    return ActionCandidate(
      id: '${house.id}',
      definition: game.setup.action.actions.firstWhere(
        (a) => a.objectName == 'casa',
      ),
      footprint: Footprint.polygon(points: house.footprint!.points),
      depth: 0,
    );
  }

  /// Puts the player one tile from the house, looking at it, and lets the
  /// game find it as the target of the action.
  Future<ActionCandidate> faceTheHouse(
    WidgetTester tester,
    ControlsGame game,
  ) async {
    final house = houseCandidate(game);
    final footprint = house.footprint;
    final from = MapPoint(
      x:
          game.objectComponents
              .firstWhere((c) => c.object.name == 'casa')
              .object
              .base
              .x -
          3,
      y:
          game.objectComponents
              .firstWhere((c) => c.object.name == 'casa')
              .object
              .base
              .y -
          3,
    );
    final near = footprint.nearestPoint(from)!;
    final dx = from.x - near.x;
    final dy = from.y - near.y;
    final length = math.sqrt(dx * dx + dy * dy);
    game.player.base = MapPoint(
      x: near.x + dx / length,
      y: near.y + dy / length,
    );
    game.facing.arrivedAt(base: game.player.base, footprint: footprint);
    await h.advance(tester, game, 20);
    expect(game.action.target?.id, house.id);
    return house;
  }

  /// A finger down in the hole, with [milliseconds] of time going by.
  Future<void> press(
    WidgetTester tester,
    ControlsGame game, {
    int id = 1,
    Vector2? at,
    int milliseconds = 100,
  }) async {
    game.pointerDown(id, at ?? inHole);
    await h.advance(tester, game, milliseconds);
  }

  group('the button', () {
    testWidgets('is in the hole opposite to the joystick, on the left', (
      tester,
    ) async {
      final game = await pump(tester);
      expect(game.action.button.position, Vector2(720, 304));
      expect(game.action.button.size, Vector2.all(88));
      expect(game.action.button.text, 'actionUse');
    });

    testWidgets('on the right, with the joystick on the left side of the '
        'other', (tester) async {
      final game = await pump(tester, side: JoystickSide.right);
      expect(game.action.button.position, Vector2(80, 304));
    });

    testWidgets('changing the side of the joystick moves the button', (
      tester,
    ) async {
      final game = await pump(tester);
      game.joystickSide = JoystickSide.right;
      expect(game.action.button.position, Vector2(80, 304));
      game.joystickSide = JoystickSide.left;
      expect(game.action.button.position, Vector2(720, 304));
    });

    testWidgets('shows the translated texts it is given', (tester) async {
      final game = await pump(tester, texts: {'actionUse': 'Usar'});
      expect(game.action.button.text, 'Usar');
      game.actionTexts = {'actionUse': 'Use'};
      expect(game.action.button.text, 'Use');
    });

    testWidgets('stays inside the safe zone on another canvas', (
      tester,
    ) async {
      final game = await pump(tester, size: const Size(1000, 450));
      final b = game.action.button;
      expect(b.position.x + 48, lessThanOrEqualTo(1000 - 32));
      expect(b.position.y + 48, lessThanOrEqualTo(450 - 8));
    });
  });

  group('pressing it', () {
    testWidgets('down sinks it; up inside logs "use" with no target', (
      tester,
    ) async {
      final game = await pump(tester);
      await press(tester, game);
      expect(game.action.button.isSunk, isFalse); // the 80 ms went by
      game.pointerUp(1);
      expect(debugs(), ['action=use target=none']);
    });

    testWidgets('sinks for 80 ms as soon as it goes down', (tester) async {
      final game = await pump(tester);
      game.pointerDown(1, inHole);
      expect(game.action.button.isSunk, isTrue);
      await h.advance(tester, game, 70);
      expect(game.action.button.isSunk, isTrue);
      await h.advance(tester, game, 10);
      expect(game.action.button.isSunk, isFalse);
    });

    testWidgets('nothing is logged before the finger rises', (tester) async {
      final game = await pump(tester);
      await press(tester, game);
      expect(debugs(), isEmpty);
    });

    testWidgets('held: one action, at release, no repeats', (tester) async {
      final game = await pump(tester);
      await press(tester, game, milliseconds: 2000);
      expect(debugs(), isEmpty);
      game.pointerUp(1);
      await h.advance(tester, game, 500);
      expect(debugs(), hasLength(1));
    });

    testWidgets('up on the exact border of the hole still presses', (
      tester,
    ) async {
      final game = await pump(tester);
      await press(tester, game);
      game
        ..pointerMove(1, Vector2(768, 352))
        ..pointerUp(1);
      expect(debugs(), hasLength(1));
    });

    testWidgets('the target is the one of the down, and the contour blinks', (
      tester,
    ) async {
      final game = await pump(tester);
      final house = await faceTheHouse(tester, game);
      expect(game.action.button.text, 'actionEnter');
      expect(game.action.button.opacity, 1);

      game.pointerDown(1, inHole);
      // The target changes while the finger is down: the action is still the
      // one that was seen.
      game.action.setTarget(null);
      game.pointerUp(1);

      expect(debugs(), ['action=enter target=${house.id}']);
    });

    testWidgets('with a target the contour blinks when it is done', (
      tester,
    ) async {
      final game = await pump(tester);
      await faceTheHouse(tester, game);
      game.pointerDown(1, inHole);
      await h.advance(tester, game, 20);
      game.pointerUp(1);
      expect(game.action.contour.isBlinking, isTrue);
      await h.advance(tester, game, 150);
      expect(game.action.contour.isBlinking, isFalse);
    });

    testWidgets('with no target there is no blink', (tester) async {
      final game = await pump(tester);
      await press(tester, game);
      game.pointerUp(1);
      expect(game.action.contour.isBlinking, isFalse);
    });
  });

  group('it is interface, not ground', () {
    testWidgets('a short tap in the hole is no tap to go', (tester) async {
      final game = await pump(tester);
      await press(tester, game);
      game.pointerUp(1);
      await h.settle(tester, game);
      expect(game.hasRoute, isFalse);
      expect(game.marker.isShown, isFalse);
    });

    testWidgets('a held finger in the hole is no joystick', (tester) async {
      final game = await pump(tester, side: JoystickSide.right);
      await press(tester, game, at: Vector2(80, 304), milliseconds: 500);
      expect(game.joystick.isShown, isFalse);
    });

    testWidgets('a finger of the button does not stop the route', (
      tester,
    ) async {
      final game = await pump(tester);
      game.pointerDown(1, Vector2(500, 100));
      await h.advance(tester, game, 100);
      game.pointerUp(1);
      await h.settle(tester, game);
      expect(game.hasRoute, isTrue);

      await press(tester, game, id: 2);
      game.pointerUp(2);
      await h.advance(tester, game, 100);

      expect(game.hasRoute, isTrue);
      expect(game.marker.isShown, isTrue);
      expect(debugs(), hasLength(1));
    });

    testWidgets('with a finger on the joystick, another presses', (
      tester,
    ) async {
      final game = await pump(tester);
      game.pointerDown(1, Vector2(200, 250));
      await h.advance(tester, game, 250);
      expect(game.joystick.isShown, isTrue);

      await press(tester, game, id: 2);
      game.pointerUp(2);

      expect(debugs(), ['action=use target=none']);
      expect(game.joystick.isShown, isTrue);
      game.pointerMove(1, Vector2(260, 250));
      await h.advance(tester, game, 100);
      expect(game.joystick.isShown, isTrue);
    });

    testWidgets('a finger that goes down on the ground in the joystick zone '
        'is not hurt by the button', (tester) async {
      final game = await pump(tester);
      await press(tester, game);
      game.pointerDown(2, Vector2(200, 250));
      await h.advance(tester, game, 250);
      expect(game.joystick.isShown, isTrue);
    });
  });

  group('the fingers of the button', () {
    testWidgets('the first counts, a second one is ignored', (tester) async {
      final game = await pump(tester);
      await press(tester, game);
      game
        ..pointerDown(2, Vector2(700, 300))
        ..pointerUp(2);
      expect(debugs(), isEmpty);
      game.pointerUp(1);
      expect(debugs(), hasLength(1));
    });

    testWidgets('a finger that comes in sliding does not press', (
      tester,
    ) async {
      final game = await pump(tester);
      game.pointerDown(1, Vector2(500, 300));
      await h.advance(tester, game, 50);
      game
        ..pointerMove(1, inHole)
        ..pointerUp(1);
      expect(debugs(), isEmpty);
      expect(game.action.button.isSunk, isFalse);
    });

    testWidgets('a finger that starts on the button and leaves it is '
        'discarded', (tester) async {
      final game = await pump(tester);
      game
        ..pointerDown(1, inHole)
        ..pointerMove(1, outHole);
      expect(game.action.button.isSunk, isFalse);
      game
        ..pointerMove(1, inHole)
        ..pointerUp(1);
      expect(debugs(), isEmpty);
      expect(game.hasRoute, isFalse);
      expect(game.joystick.isShown, isFalse);
    });

    testWidgets('up outside the hole does nothing', (tester) async {
      final game = await pump(tester);
      await press(tester, game);
      game
        ..pointerMove(1, Vector2(660, 300))
        ..pointerUp(1);
      expect(debugs(), isEmpty);
    });

    testWidgets('the border of the hole is inside', (tester) async {
      final game = await pump(tester);
      await press(tester, game, at: nearHoleEdge);
      game.pointerUp(1);
      expect(debugs(), hasLength(1));
    });

    testWidgets('just outside the border is ground', (tester) async {
      final game = await pump(tester);
      game
        ..pointerDown(1, Vector2(671, 256))
        ..pointerUp(1);
      await h.settle(tester, game);
      expect(debugs(), isEmpty);
      expect(game.hasRoute, isTrue);
    });
  });

  group('everything that cancels a press', () {
    testWidgets('the app going to the background: no action, button up', (
      tester,
    ) async {
      final game = await pump(tester);
      game
        ..pointerDown(1, inHole)
        ..lifecycleStateChange(AppLifecycleState.paused);
      expect(game.action.button.isSunk, isFalse);
      game.pointerUp(1);
      expect(debugs(), isEmpty);
    });

    testWidgets('a cancelled touch: no action', (tester) async {
      final game = await pump(tester);
      game
        ..pointerDown(1, inHole)
        ..pointerCancel()
        ..pointerUp(1);
      expect(debugs(), isEmpty);
    });

    testWidgets('a new size of the canvas: no action, still laid out', (
      tester,
    ) async {
      final game = await pump(tester);
      game.pointerDown(1, inHole);
      tester.view.physicalSize = const Size(1000, 450);
      await tester.pump();
      game
        ..onGameResize(Vector2(1000, 450))
        ..pointerUp(1);
      expect(debugs(), isEmpty);
      expect(game.action.button.position.x, 1000 - 32 - 48);
      expect(game.action.button.position.y, 450 - 8 - 48);
    });

    testWidgets('a new side of the joystick: no action', (tester) async {
      final game = await pump(tester);
      game
        ..pointerDown(1, inHole)
        ..joystickSide = JoystickSide.right
        ..pointerUp(1);
      expect(debugs(), isEmpty);
    });

    testWidgets('after a cancel, a new press works', (tester) async {
      final game = await pump(tester);
      game
        ..pointerDown(1, inHole)
        ..pointerCancel();
      await press(tester, game, id: 2);
      game.pointerUp(2);
      expect(debugs(), hasLength(1));
    });
  });

  group('the direction that the player faces', () {
    double dot(MapPoint a, MapPoint b) => a.x * b.x + a.y * b.y;

    testWidgets('starts facing down on the screen', (tester) async {
      final game = await pump(tester);
      final f = game.facing.facing;
      final base = game.projection.toScreen(game.player.base);
      final ahead = game.projection.toScreen(
        MapPoint(x: game.player.base.x + f.x, y: game.player.base.y + f.y),
      );
      expect(ahead.x - base.x, closeTo(0, 1e-9));
      expect(ahead.y - base.y, greaterThan(0));
    });

    testWidgets('the joystick turns it to where the player really goes', (
      tester,
    ) async {
      final game = await pump(tester);
      final before = game.player.base;
      game.pointerDown(1, Vector2(200, 250));
      await h.advance(tester, game, 250);
      game.pointerMove(1, Vector2(300, 250)); // to the right on the screen
      await h.advance(tester, game, 300);
      final moved = game.player.base;
      final real = MapPoint(x: moved.x - before.x, y: moved.y - before.y);
      final length = math.sqrt(dot(real, real));
      expect(length, greaterThan(0.1));
      expect(
        dot(
          game.facing.facing,
          MapPoint(x: real.x / length, y: real.y / length),
        ),
        greaterThan(0.99),
      );
    });

    testWidgets('a joystick tilt under 10 % does not turn it', (tester) async {
      final game = await pump(tester);
      final before = game.facing.facing;
      game.pointerDown(1, Vector2(200, 250));
      await h.advance(tester, game, 250);
      game.pointerMove(1, Vector2(202, 250)); // 2 dp of 32: 6 %
      await h.advance(tester, game, 300);
      expect(game.facing.facing, before);
    });

    testWidgets('a wall does not turn it', (tester) async {
      // A move that the map does not let advance at all.
      final game = await h.pump(
        tester,
        logger: logger,
        moveOnMap: _WallMove(),
      );
      final before = game.facing.facing;
      game.pointerDown(1, Vector2(200, 250));
      await h.advance(tester, game, 250);
      game.pointerMove(1, Vector2(300, 250));
      await h.advance(tester, game, 300);
      expect(game.facing.facing, before);
    });

    testWidgets('ending a route on an object turns it towards the object', (
      tester,
    ) async {
      final game = await pump(tester);
      game.player.base = h.tile(game, 1250, 650);
      await h.advance(tester, game, 10);
      final house = game.objectComponents
          .firstWhere((c) => c.object.name == 'casa')
          .object;
      final canvas = game.camera.localToGlobal(Vector2(1500, 560));

      game.pointerDown(1, canvas);
      await h.advance(tester, game, 100);
      game.pointerUp(1);
      await h.settle(tester, game);
      await h.walkRoute(tester, game);

      final nearest = Footprint.polygon(
        points: house.footprint!.points,
      ).nearestPoint(game.player.base)!;
      final wanted = MapPoint(
        x: nearest.x - game.player.base.x,
        y: nearest.y - game.player.base.y,
      );
      final length = math.sqrt(dot(wanted, wanted));
      expect(length, greaterThan(0));
      expect(
        dot(
          game.facing.facing,
          MapPoint(x: wanted.x / length, y: wanted.y / length),
        ),
        greaterThan(0.99),
      );
    });

    testWidgets('a cancelled route keeps the last real direction', (
      tester,
    ) async {
      final game = await pump(tester);
      game.player.base = h.tile(game, 1250, 650);
      await h.advance(tester, game, 10);
      game.pointerDown(1, Vector2(500, 100));
      await h.advance(tester, game, 100);
      game.pointerUp(1);
      await h.settle(tester, game);
      await h.advance(tester, game, 200);
      final walking = game.facing.facing;

      game.pointerCancel();
      await h.advance(tester, game, 200);

      expect(game.facing.facing, walking);
    });

    testWidgets('a new game starts facing down again', (tester) async {
      final first = await pump(tester);
      final start = first.facing.facing;
      first.pointerDown(1, Vector2(200, 250));
      await h.advance(tester, first, 250);
      first.pointerMove(1, Vector2(300, 250));
      await h.advance(tester, first, 300);
      expect(first.facing.facing, isNot(start));

      final second = await pump(tester);
      expect(second.facing.facing, start);
      expect(second.action.target, isNull);
    });
  });
}

class _WallMove extends MoveOnMap {
  @override
  Future<Either<Failure, MapPoint>> call(MoveParams params) async =>
      right(params.from);
}
