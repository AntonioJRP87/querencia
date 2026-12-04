import 'dart:math' as math;

import 'package:querencia/features/controls/domain/entities/footprint.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';

/// The direction that the player faces, as a unit vector in tiles.
///
/// It is the one of the last **real** displacement (what the map let the
/// player move, not what was asked), so a wall or a stopped player keeps it.
/// A joystick tilt below [minTilt] does not turn it either (the dead zone is
/// only for facing: the movement is not touched). A route that ends on an
/// object turns the player towards it. It starts, and starts again when the
/// map is opened, facing down on the screen.
class FacingModel {
  /// Creates the model facing [initial] (a unit vector).
  FacingModel({required MapPoint initial, required this.minTilt})
    : _initial = initial,
      _facing = initial;

  /// Creates the model facing down on the screen, which in tiles is the
  /// direction that the projection gives to a step down.
  factory FacingModel.facingDown({
    required IsometricProjection projection,
    required double minTilt,
  }) {
    final top = projection.toMap(const ScreenPoint(x: 0, y: 0));
    final down = projection.toMap(const ScreenPoint(x: 0, y: 1));
    return FacingModel(
      initial: _unit(down.x - top.x, down.y - top.y)!,
      minTilt: minTilt,
    );
  }

  /// The tilt of the joystick (0 to 1) under which the facing does not turn.
  final double minTilt;

  final MapPoint _initial;
  MapPoint _facing;

  static const double _minDisplacement = 1e-6;

  /// The direction that the player faces now.
  MapPoint get facing => _facing;

  /// Goes back to facing down on the screen (the map has been opened).
  void reset() => _facing = _initial;

  /// The player went from [from] to [to] (the real positions). [joystickTilt]
  /// is the tilt of the joystick if the movement is the joystick's.
  void moved({
    required MapPoint from,
    required MapPoint to,
    double? joystickTilt,
  }) {
    if (joystickTilt != null && joystickTilt < minTilt) return;
    final unit = _unit(to.x - from.x, to.y - from.y);
    if (unit != null) _facing = unit;
  }

  /// A route ended with the player at [base] on an object with [footprint]:
  /// the player turns towards its nearest point. If the player is inside it
  /// (distance 0) there is no direction to turn to.
  void arrivedAt({required MapPoint base, required Footprint footprint}) {
    final nearest = footprint.nearestPoint(base);
    if (nearest == null) return;
    final unit = _unit(nearest.x - base.x, nearest.y - base.y);
    if (unit != null) _facing = unit;
  }

  /// The unit vector of `(dx, dy)`, or null if it is too short or not a number.
  static MapPoint? _unit(double dx, double dy) {
    final length = math.sqrt(dx * dx + dy * dy);
    if (!length.isFinite || length < _minDisplacement) return null;
    return MapPoint(x: dx / length, y: dy / length);
  }
}
