import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/joystick_reading.dart';
import 'package:querencia/features/controls/domain/entities/move_command.dart';
import 'package:querencia/features/controls/domain/entities/movement_state.dart';
import 'package:querencia/features/controls/domain/services/joystick_model.dart';
import 'package:querencia/features/controls/domain/services/movement_mapper.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';

void main() {
  const controls = ControlsRules(
    joystickBaseDp: 112,
    joystickThumbDp: 48,
    joystickRestOpacity: 0.4,
    restZoneDp: 128,
    holdMilliseconds: 200,
    tapSlopDp: 8,
    runTiltThreshold: 0.5,
    walkTilesPerSecond: 3,
    runTilesPerSecond: 5,
    walkTiredTilesPerSecond: 0.96,
    pathCellTiles: 0.5,
    stuckSeconds: 0.5,
    dogMinTiles: 2,
    dogMaxTiles: 3,
    dogTilesPerSecond: 6,
    dogRepathSeconds: 0.5,
  );
  const mapRules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
    cameraMarginTiles: 2,
    cameraMarginVerticalTiles: 2,
  );
  const mapper = MovementMapper(controls: controls, mapRules: mapRules);
  const model = JoystickModel(controls);

  /// What a tile takes on the screen along one of its axes, in pixels.
  final axis = math.sqrt(64 * 64 + 32 * 32);

  JoystickReading reading(double tilt, {ScreenPoint? direction}) =>
      JoystickReading(
        thumbOffset: const ScreenPoint(x: 0, y: 0),
        direction: direction ?? const ScreenPoint(x: 1, y: 0),
        tilt: tilt,
      );

  /// Where a displacement on the map, in tiles, is seen: the vector that it
  /// makes on the screen.
  ScreenPoint onScreen(MapPoint delta) => ScreenPoint(
    x: (delta.x - delta.y) * 128 / 2,
    y: (delta.x + delta.y) * 64 / 2,
  );

  double length(ScreenPoint p) => math.sqrt(p.x * p.x + p.y * p.y);

  group('the state of the movement', () {
    test('has three of them', () {
      expect(MovementState.values, [
        MovementState.idle,
        MovementState.walking,
        MovementState.running,
      ]);
    });

    test('is idle with no tilt', () {
      final command = mapper.commandFor(reading(0));

      expect(command.state, MovementState.idle);
      expect(command.tilesPerSecond, 0);
    });

    test('is walking under 50 % of tilt', () {
      for (final tilt in [0.01, 0.2, 0.49, 0.4999]) {
        final command = mapper.commandFor(reading(tilt));

        expect(command.state, MovementState.walking, reason: '$tilt');
        expect(command.tilesPerSecond, 3, reason: '$tilt');
      }
    });

    test('is running from 50 % of tilt', () {
      for (final tilt in [0.5, 0.51, 0.9, 1.0]) {
        final command = mapper.commandFor(reading(tilt));

        expect(command.state, MovementState.running, reason: '$tilt');
        expect(command.tilesPerSecond, 5, reason: '$tilt');
      }
    });

    test('follows the threshold of the rules', () {
      final strict = MovementMapper(
        controls: controls.copyWith(runTiltThreshold: 0.8),
        mapRules: mapRules,
      );

      expect(strict.commandFor(reading(0.7)).state, MovementState.walking);
      expect(strict.commandFor(reading(0.8)).state, MovementState.running);
    });

    test('follows the speeds of the rules', () {
      final faster = MovementMapper(
        controls: controls.copyWith(
          walkTilesPerSecond: 2,
          runTilesPerSecond: 7,
          walkTiredTilesPerSecond: 0.96,
        ),
        mapRules: mapRules,
      );

      expect(faster.commandFor(reading(0.3)).tilesPerSecond, 2);
      expect(faster.commandFor(reading(0.9)).tilesPerSecond, 7);
    });

    test('is a piece of data of its own, apart from the joystick', () {
      // The command has the state; whoever uses it later (the energy) reads it
      // without knowing the joystick.
      final command = mapper.commandFor(reading(0.9));

      expect(command, isA<MoveCommand>());
      expect(command.state, MovementState.running);
    });

    test('keeps the direction of the joystick', () {
      final command = mapper.commandFor(
        reading(0.3, direction: const ScreenPoint(x: 0, y: -1)),
      );

      expect(command.direction, const ScreenPoint(x: 0, y: -1));
    });

    test('a read of the joystick gives the same state at the same tilt', () {
      // From the finger to the command, with the sizes of the GDD: 16 dp is
      // 50 % of the 32 dp of travel.
      expect(
        mapper.commandFor(model.read(const ScreenPoint(x: 15.9, y: 0))).state,
        MovementState.walking,
      );
      expect(
        mapper.commandFor(model.read(const ScreenPoint(x: 16, y: 0))).state,
        MovementState.running,
      );
    });
  });

  group('the stopped command', () {
    test('has no direction, no speed and is idle', () {
      expect(MoveCommand.idle.state, MovementState.idle);
      expect(MoveCommand.idle.tilesPerSecond, 0);
      expect(MoveCommand.idle.direction, const ScreenPoint(x: 0, y: 0));
    });
  });

  group('the displacement on the map', () {
    test('to the right of the screen is a step in x and one back in y', () {
      final delta = mapper.displacement(
        mapper.commandFor(reading(0.3)),
        const Duration(seconds: 1),
      );

      // 3 tiles per second along an axis of the tile: 3 × 71.55 px per
      // second, to the right.
      expect(delta.x, closeTo(3 * axis / 128, 1e-9));
      expect(delta.y, closeTo(-3 * axis / 128, 1e-9));
    });

    test('down the screen goes along x and y alike', () {
      final delta = mapper.displacement(
        mapper.commandFor(
          reading(0.3, direction: const ScreenPoint(x: 0, y: 1)),
        ),
        const Duration(seconds: 1),
      );

      expect(delta.x, closeTo(3 * axis / 64, 1e-9));
      expect(delta.y, closeTo(3 * axis / 64, 1e-9));
    });

    test('along an axis of the tile it moves exactly the speed', () {
      // Down and right on the screen with the slope of the tile: the axis x.
      final direction = ScreenPoint(x: 64 / axis, y: 32 / axis);

      final delta = mapper.displacement(
        mapper.commandFor(reading(0.3, direction: direction)),
        const Duration(seconds: 1),
      );

      expect(delta.x, closeTo(3, 1e-9));
      expect(delta.y, closeTo(0, 1e-9));
    });

    test('is as fast on the screen in every direction', () {
      for (var degrees = 0; degrees < 360; degrees += 10) {
        final angle = degrees * math.pi / 180;
        final direction = ScreenPoint(x: math.cos(angle), y: math.sin(angle));

        final delta = mapper.displacement(
          mapper.commandFor(reading(0.3, direction: direction)),
          const Duration(seconds: 1),
        );

        expect(
          length(onScreen(delta)),
          closeTo(3 * axis, 1e-9),
          reason: '$degrees°',
        );
      }
    });

    test('goes in the direction of the joystick on the screen', () {
      for (var degrees = 0; degrees < 360; degrees += 15) {
        final angle = degrees * math.pi / 180;
        final direction = ScreenPoint(x: math.cos(angle), y: math.sin(angle));

        final delta = mapper.displacement(
          mapper.commandFor(reading(0.9, direction: direction)),
          const Duration(milliseconds: 500),
        );

        final seen = onScreen(delta);
        expect(seen.x / length(seen), closeTo(direction.x, 1e-9));
        expect(seen.y / length(seen), closeTo(direction.y, 1e-9));
      }
    });

    test('running is faster than walking, by the rules', () {
      const direction = ScreenPoint(x: 1, y: 0);
      final walk = mapper.displacement(
        mapper.commandFor(reading(0.3, direction: direction)),
        const Duration(seconds: 1),
      );
      final run = mapper.displacement(
        mapper.commandFor(reading(0.9, direction: direction)),
        const Duration(seconds: 1),
      );

      expect(
        length(onScreen(run)) / length(onScreen(walk)),
        closeTo(5 / 3, 1e-9),
      );
    });

    test('is proportional to the time of the step', () {
      final command = mapper.commandFor(reading(0.3));

      final whole = mapper.displacement(command, const Duration(seconds: 1));
      final part = mapper.displacement(
        command,
        const Duration(milliseconds: 250),
      );

      expect(part.x, closeTo(whole.x / 4, 1e-9));
      expect(part.y, closeTo(whole.y / 4, 1e-9));
    });

    test('is nothing when the movement is idle', () {
      expect(
        mapper.displacement(
          mapper.commandFor(reading(0)),
          const Duration(seconds: 1),
        ),
        MapPoint.zero,
      );
      expect(
        mapper.displacement(MoveCommand.idle, const Duration(seconds: 1)),
        MapPoint.zero,
      );
    });

    test('is nothing when no time has passed', () {
      final command = mapper.commandFor(reading(0.9));

      expect(mapper.displacement(command, Duration.zero), MapPoint.zero);
      expect(
        mapper.displacement(command, const Duration(milliseconds: -16)),
        MapPoint.zero,
      );
    });

    test('with the size of the tile of the rules', () {
      final wide = MovementMapper(
        controls: controls,
        mapRules: mapRules.copyWith(tileWidth: 256, tileHeight: 128),
      );

      final delta = wide.displacement(
        wide.commandFor(reading(0.3)),
        const Duration(seconds: 1),
      );

      // The tile is twice as big: so is what it takes on the screen, and the
      // step on the map is the same.
      expect(delta.x, closeTo(3 * axis * 2 / 256, 1e-9));
    });
  });

  group('the length of a step along a route', () {
    test('along an axis of the tile it is the speed of walking', () {
      final tiles = mapper.walkDistance(
        from: MapPoint.zero,
        towards: const MapPoint(x: 10, y: 0),
        dt: const Duration(seconds: 1),
      );

      expect(tiles, closeTo(3, 1e-9));
    });

    test('along the other axis too', () {
      final tiles = mapper.walkDistance(
        from: const MapPoint(x: 2, y: 2),
        towards: const MapPoint(x: 2, y: -8),
        dt: const Duration(seconds: 1),
      );

      expect(tiles, closeTo(3, 1e-9));
    });

    test('to the right of the screen it takes fewer tiles, as it is wider', () {
      // A tile along (1, -1) is 128 px wide on the screen, and the walk is
      // 3 axes of a tile per second: 214.7 px, so 2.37 tiles of that slant.
      final tiles = mapper.walkDistance(
        from: MapPoint.zero,
        towards: const MapPoint(x: 5, y: -5),
        dt: const Duration(seconds: 1),
      );

      expect(tiles, closeTo(3 * axis / (128 / math.sqrt2), 1e-9));
      expect(tiles, lessThan(3));
    });

    test('is as fast on the screen in every direction', () {
      for (var degrees = 0; degrees < 360; degrees += 10) {
        final angle = degrees * math.pi / 180;
        final towards = MapPoint(x: math.cos(angle), y: math.sin(angle));

        final tiles = mapper.walkDistance(
          from: MapPoint.zero,
          towards: towards,
          dt: const Duration(seconds: 1),
        );

        final step = MapPoint(x: towards.x * tiles, y: towards.y * tiles);
        expect(
          length(onScreen(step)),
          closeTo(3 * axis, 1e-9),
          reason: '$degrees',
        );
      }
    });

    test(
      'is the same as the one that the joystick makes in that direction',
      () {
        // The joystick to the right and a route to the right take the same way.
        final joystick = mapper.displacement(
          mapper.commandFor(reading(0.3)),
          const Duration(seconds: 1),
        );
        final route = mapper.walkDistance(
          from: MapPoint.zero,
          towards: const MapPoint(x: 5, y: -5),
          dt: const Duration(seconds: 1),
        );

        expect(
          route,
          closeTo(
            math.sqrt(joystick.x * joystick.x + joystick.y * joystick.y),
            1e-9,
          ),
        );
      },
    );

    test('is proportional to the time', () {
      const towards = MapPoint(x: 3, y: 1);

      final whole = mapper.walkDistance(
        from: MapPoint.zero,
        towards: towards,
        dt: const Duration(seconds: 1),
      );
      final part = mapper.walkDistance(
        from: MapPoint.zero,
        towards: towards,
        dt: const Duration(milliseconds: 250),
      );

      expect(part, closeTo(whole / 4, 1e-9));
    });

    test('does not depend on how far the point is', () {
      final near = mapper.walkDistance(
        from: MapPoint.zero,
        towards: const MapPoint(x: 1, y: 1),
        dt: const Duration(seconds: 1),
      );
      final far = mapper.walkDistance(
        from: MapPoint.zero,
        towards: const MapPoint(x: 100, y: 100),
        dt: const Duration(seconds: 1),
      );

      expect(near, closeTo(far, 1e-9));
    });

    test('is nothing with no time or when the point is the same', () {
      expect(
        mapper.walkDistance(
          from: MapPoint.zero,
          towards: const MapPoint(x: 5, y: 0),
          dt: Duration.zero,
        ),
        0,
      );
      expect(
        mapper.walkDistance(
          from: MapPoint.zero,
          towards: const MapPoint(x: 5, y: 0),
          dt: const Duration(milliseconds: -5),
        ),
        0,
      );
      expect(
        mapper.walkDistance(
          from: const MapPoint(x: 2, y: 2),
          towards: const MapPoint(x: 2, y: 2),
          dt: const Duration(seconds: 1),
        ),
        0,
      );
    });

    test('follows the speed of walking of the rules', () {
      final faster = MovementMapper(
        controls: controls.copyWith(walkTilesPerSecond: 4),
        mapRules: mapRules,
      );

      final tiles = faster.walkDistance(
        from: MapPoint.zero,
        towards: const MapPoint(x: 10, y: 0),
        dt: const Duration(seconds: 1),
      );

      expect(tiles, closeTo(4, 1e-9));
    });
  });

  group('the length of a step at any speed', () {
    test('at the speed of the dog along an axis of the tile', () {
      final tiles = mapper.stepDistance(
        tilesPerSecond: 6,
        from: MapPoint.zero,
        towards: const MapPoint(x: 10, y: 0),
        dt: const Duration(seconds: 1),
      );

      expect(tiles, closeTo(6, 1e-9));
    });

    test('is the one of walking when the speed is the one of walking', () {
      const from = MapPoint(x: 1, y: 2);
      const towards = MapPoint(x: 9, y: -4);
      const dt = Duration(milliseconds: 300);

      expect(
        mapper.stepDistance(
          tilesPerSecond: controls.walkTilesPerSecond,
          from: from,
          towards: towards,
          dt: dt,
        ),
        mapper.walkDistance(from: from, towards: towards, dt: dt),
      );
    });

    test('is proportional to the speed', () {
      const towards = MapPoint(x: 4, y: 7);

      final slow = mapper.stepDistance(
        tilesPerSecond: 2,
        from: MapPoint.zero,
        towards: towards,
        dt: const Duration(seconds: 1),
      );
      final fast = mapper.stepDistance(
        tilesPerSecond: 6,
        from: MapPoint.zero,
        towards: towards,
        dt: const Duration(seconds: 1),
      );

      expect(fast, closeTo(slow * 3, 1e-9));
    });

    test('is nothing with no speed', () {
      expect(
        mapper.stepDistance(
          tilesPerSecond: 0,
          from: MapPoint.zero,
          towards: const MapPoint(x: 5, y: 0),
          dt: const Duration(seconds: 1),
        ),
        0,
      );
    });
  });

  group('JoystickReading and MoveCommand', () {
    test('compare by value', () {
      expect(reading(0.3), reading(0.3));
      expect(reading(0.3), isNot(reading(0.4)));
      expect(mapper.commandFor(reading(0.3)), mapper.commandFor(reading(0.3)));
      expect(
        mapper.commandFor(reading(0.3)),
        isNot(mapper.commandFor(reading(0.9))),
      );
    });
  });
}
