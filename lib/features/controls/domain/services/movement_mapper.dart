import 'dart:math' as math;

import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/joystick_reading.dart';
import 'package:querencia/features/controls/domain/entities/move_command.dart';
import 'package:querencia/features/controls/domain/entities/movement_state.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';

/// Turns what the joystick says into movement: the state (idle, walking or
/// running), the speed and how far the player goes on the map in a step.
///
/// Only the state decides the speed, not how much the joystick is tilted
/// beyond the threshold: the player walks or runs. The speed is the same in
/// every direction **on the screen**: in an isometric view a step to the right
/// covers twice as many pixels per tile as a step down, and moving at the same
/// speed in tiles would make going sideways twice as fast as going up or
/// down. So "tiles per second" is what the speed is along an axis of the tile,
/// and the pixels per second that it makes are used in every direction.
class MovementMapper {
  /// Creates the mapper with the rules of the controls and of the map (for the
  /// size of the tile).
  const MovementMapper({required this._controls, required this._mapRules});

  final ControlsRules _controls;
  final MapRules _mapRules;

  /// The command for [reading]: idle with no tilt, walking under the
  /// threshold of the rules and running from it.
  MoveCommand commandFor(JoystickReading reading) {
    if (reading.tilt <= 0) return MoveCommand.idle;
    final running = reading.tilt >= _controls.runTiltThreshold;
    return MoveCommand(
      direction: reading.direction,
      state: running ? MovementState.running : MovementState.walking,
      tilesPerSecond: running
          ? _controls.runTilesPerSecond
          : _controls.walkTilesPerSecond,
    );
  }

  /// How far [command] takes the player in [dt], as a vector on the plane of
  /// the map, in tiles. It is nothing if the command is idle or [dt] is not
  /// above 0.
  MapPoint displacement(MoveCommand command, Duration dt) {
    if (command.state == MovementState.idle || dt <= Duration.zero) {
      return MapPoint.zero;
    }
    final width = _mapRules.tileWidth.toDouble();
    final height = _mapRules.tileHeight.toDouble();
    final seconds = dt.inMicroseconds / Duration.microsecondsPerSecond;

    // What a tile takes on the screen along one of its axes.
    final axis = math.sqrt(width * width / 4 + height * height / 4);
    final pixels = command.tilesPerSecond * axis * seconds;
    final screenX = command.direction.x * pixels;
    final screenY = command.direction.y * pixels;

    // The same conversion as the projection, for a vector.
    return MapPoint(
      x: screenX / width + screenY / height,
      y: screenY / height - screenX / width,
    );
  }

  /// How many tiles the player goes in [dt] when it walks from [from] towards
  /// [towards], at the speed of walking and with the same speed on the screen
  /// as the joystick: a route and the joystick take the same time over the
  /// same distance on the screen, in any direction.
  ///
  /// It is the length, in tiles, along the line to [towards]; it does not
  /// depend on how far that point is. It is nothing if [dt] is not above 0 or
  /// the two points are the same.
  double walkDistance({
    required MapPoint from,
    required MapPoint towards,
    required Duration dt,
  }) => stepDistance(
    tilesPerSecond: _controls.walkTilesPerSecond,
    from: from,
    towards: towards,
    dt: dt,
  );

  /// The same as [walkDistance] at any speed, given in tiles per second along
  /// an axis of the tile (the speed of the dog, for example).
  double stepDistance({
    required double tilesPerSecond,
    required MapPoint from,
    required MapPoint towards,
    required Duration dt,
  }) {
    if (dt <= Duration.zero) return 0;
    final dx = towards.x - from.x;
    final dy = towards.y - from.y;
    final tiles = math.sqrt(dx * dx + dy * dy);
    if (tiles == 0) return 0;

    final width = _mapRules.tileWidth.toDouble();
    final height = _mapRules.tileHeight.toDouble();
    final seconds = dt.inMicroseconds / Duration.microsecondsPerSecond;
    final axis = math.sqrt(width * width / 4 + height * height / 4);

    // What the step takes on the screen, for each tile of it.
    final screenX = (dx - dy) * width / 2;
    final screenY = (dx + dy) * height / 2;
    final perTile = math.sqrt(screenX * screenX + screenY * screenY) / tiles;
    return tilesPerSecond * axis * seconds / perTile;
  }
}
