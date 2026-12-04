import 'dart:math' as math;

import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/joystick_reading.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';

/// The geometry of the floating joystick: what a finger says, and where the
/// joystick appears and rests.
///
/// Sizes are the ones of the rules: a base of 112 dp and a thumb of 48 dp,
/// whose centre can go 32 dp from the centre of the base so that the thumb
/// stays inside it. Everything is in logical pixels of the canvas, and the
/// safe zone is given by whoever knows the screen.
class JoystickModel {
  /// Creates the model with the rules of the controls.
  const JoystickModel(this._rules);

  final ControlsRules _rules;

  /// The side where the joystick is until the player says another one.
  static const JoystickSide defaultSide = JoystickSide.left;

  /// The diameter of the base, in dp.
  double get baseDiameter => _rules.joystickBaseDp;

  /// The diameter of the thumb, in dp.
  double get thumbDiameter => _rules.joystickThumbDp;

  /// How far the centre of the thumb goes from the centre of the base.
  double get travel => (_rules.joystickBaseDp - _rules.joystickThumbDp) / 2;

  /// What the joystick says when the finger is at [offset] from the centre of
  /// the base: the thumb follows the finger without leaving the base, the
  /// direction is the one of the finger and the tilt goes from 0 (the
  /// centre) to 1 (the edge).
  JoystickReading read(ScreenPoint offset) {
    final length = math.sqrt(offset.x * offset.x + offset.y * offset.y);
    if (length == 0) {
      return const JoystickReading(
        thumbOffset: ScreenPoint(x: 0, y: 0),
        direction: ScreenPoint(x: 0, y: 0),
        tilt: 0,
      );
    }
    final direction = ScreenPoint(x: offset.x / length, y: offset.y / length);
    final reach = math.min(length, travel);
    return JoystickReading(
      thumbOffset: ScreenPoint(x: direction.x * reach, y: direction.y * reach),
      direction: direction,
      tilt: reach / travel,
    );
  }

  /// The opacity of the joystick: full while it is [shown] (in use) and the
  /// one of the rules at rest.
  double opacity({required bool shown}) =>
      shown ? 1 : _rules.joystickRestOpacity;

  /// Whether [point] is in the part of the canvas where the joystick appears
  /// for [side]: the lower half of that half of the screen.
  bool isInZone(
    ScreenPoint point,
    JoystickSide side, {
    required double canvasWidth,
    required double canvasHeight,
  }) {
    if (point.y < canvasHeight / 2) return false;
    return switch (side) {
      JoystickSide.left => point.x < canvasWidth / 2,
      JoystickSide.right => point.x >= canvasWidth / 2,
    };
  }

  /// Where the centre of the joystick goes when the finger goes down at
  /// [touch]: the touch itself, moved if needed so that the whole base is
  /// inside [safeArea]. A safe zone smaller than the base keeps it in the
  /// middle.
  ScreenPoint originFor(ScreenPoint touch, ScreenRect safeArea) {
    final half = _rules.joystickBaseDp / 2;
    double limit(double value, double from, double to) {
      final low = from + half;
      final high = to - half;
      if (high < low) return (from + to) / 2;
      return value.clamp(low, high);
    }

    return ScreenPoint(
      x: limit(touch.x, safeArea.left, safeArea.right),
      y: limit(touch.y, safeArea.top, safeArea.bottom),
    );
  }

  /// The corner of [safeArea] where the joystick rests on [side]: a square of
  /// the size that the rules say, at the bottom.
  ScreenRect restZone(JoystickSide side, ScreenRect safeArea) {
    final size = _rules.restZoneDp;
    final left = switch (side) {
      JoystickSide.left => safeArea.left,
      JoystickSide.right => safeArea.right - size,
    };
    return ScreenRect(
      left: left,
      top: safeArea.bottom - size,
      right: left + size,
      bottom: safeArea.bottom,
    );
  }

  /// The centre of the joystick at rest on [side].
  ScreenPoint restCenter(JoystickSide side, ScreenRect safeArea) {
    final zone = restZone(side, safeArea);
    return ScreenPoint(
      x: (zone.left + zone.right) / 2,
      y: (zone.top + zone.bottom) / 2,
    );
  }

  /// The corner at the other side, kept free for the action button of the
  /// next spec (which needs 96 dp: the rest zone is bigger).
  ScreenRect actionHole(JoystickSide side, ScreenRect safeArea) => restZone(
    switch (side) {
      JoystickSide.left => JoystickSide.right,
      JoystickSide.right => JoystickSide.left,
    },
    safeArea,
  );
}
