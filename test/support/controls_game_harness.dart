import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/usecases/find_action_target.dart';
import 'package:querencia/features/controls/domain/usecases/find_path.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/usecases/move_on_map.dart';
import 'package:querencia/features/world_scene/domain/usecases/load_world_scene.dart';
import 'package:querencia/game/art/art_bundle.dart';
import 'package:querencia/game/controls/controls_game.dart';
import 'package:querencia/game/world_time/world_time_inputs.dart';

import 'controls_files_check.dart';
import 'map_files_check.dart';
import 'map_world_fixture.dart';

/// What the tests of the game of the controls share: the big map and the
/// rules read from the disk, a way to start the game, and a way to let the
/// time go by in steps of the test's own, with the moves of the game finished
/// before each next step.
class ControlsGameHarness {
  ControlsGameHarness._(
    this.fixture,
    this.controls,
    this.camera,
    this.action,
  ) : setup = ControlsSetup(
        map: fixture.world,
        controls: controls,
        camera: camera,
        action: action,
      );

  /// Reads the big map, its images and the rules from the disk.
  static Future<ControlsGameHarness> load() async => ControlsGameHarness._(
    await MapWorldFixture.load(fileName: bigMapFile),
    await readControlsRules(),
    await readCameraRules(),
    await readActionRules(),
  );

  /// The rules of the action button, from the disk.
  final ActionRules action;

  /// The big map, with a bundle that serves its file and its images.
  final MapWorldFixture fixture;

  /// The rules of the controls.
  final ControlsRules controls;

  /// The rules of the camera.
  final CameraRules camera;

  /// The map and the rules together, as the game gets them.
  final ControlsSetup setup;

  /// Starts the game on a canvas of [size] and waits until it is loaded.
  Future<ControlsGame> pump(
    WidgetTester tester, {
    ControlsSetup? with_,
    MoveOnMap moveOnMap = const MoveOnMap(),
    FindPath? findPath,
    FindActionTarget? findActionTarget,
    AppLogger? logger,
    Size size = const Size(800, 360),
    JoystickSide side = JoystickSide.left,
    Map<String, String> actionTexts = const {},
    ArtBundle? art,
    WorldSceneSetup? scene,
    WorldTimeInputs? worldTime,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final game = ControlsGame(
      setup: with_ ?? setup,
      bundle: fixture.bundle,
      moveOnMap: moveOnMap,
      findPath: findPath,
      findActionTarget: findActionTarget,
      logger: logger,
      joystickSide: side,
      actionTexts: actionTexts,
      art: art,
      scene: scene,
      worldTime: worldTime,
    );
    await tester.runAsync(() async {
      await tester.pumpWidget(GameWidget(game: game));
      await game.toBeLoaded();
    });
    await tester.pump();
    return game;
  }

  /// Lets [milliseconds] go by in steps of [step]; [onStep] is called after
  /// each one.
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

  /// Lets the game go on until the route of the player is over, or [limit]
  /// milliseconds; it gives the time that went by.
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

  /// Waits for the moves and the paths of the game that are not over.
  Future<void> settle(WidgetTester tester, ControlsGame game) =>
      tester.runAsync(game.settled);

  /// Where the player is on the screen.
  ScreenPoint playerOnScreen(ControlsGame game) =>
      game.projection.toScreen(game.player.base);

  /// Where the dog is on the screen.
  ScreenPoint dogOnScreen(ControlsGame game) =>
      game.projection.toScreen(game.dog.base);

  /// The point of the map that is at ([x], [y]) on the screen.
  MapPoint tile(ControlsGame game, double x, double y) =>
      game.projection.toMap(ScreenPoint(x: x, y: y));

  /// The distance between two points of the map, in tiles.
  double distance(MapPoint a, MapPoint b) =>
      math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

  /// The centre of what the camera shows, in pixels of the map.
  Vector2 cameraCentre(ControlsGame game) => game.camera.viewfinder.position;

  /// The half of what the camera shows, in pixels of the map.
  Vector2 cameraHalf(ControlsGame game, Size canvas) => Vector2(
    canvas.width / game.camera.viewfinder.zoom / 2,
    canvas.height / game.camera.viewfinder.zoom / 2,
  );
}
