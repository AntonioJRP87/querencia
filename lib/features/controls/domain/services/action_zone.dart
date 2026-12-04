import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';

/// Where the action button is: a square hole in the lower corner of the side
/// opposite to the joystick, inside the safe zone.
///
/// The hole is interface, not ground: a finger that goes down in it is not a
/// touch to walk. Everything is in logical pixels of the canvas, and the safe
/// zone (which already knows the size of the canvas) is given by whoever knows
/// the screen.
class ActionZone {
  /// Creates the zone with the side of the hole, in dp (96 in the rules).
  const ActionZone(this.holeDp);

  /// The side of the hole, in dp.
  final double holeDp;

  /// The hole when the joystick is on [side]: in the corner of [safeArea] at
  /// the other side, at the bottom.
  ScreenRect hole(JoystickSide side, ScreenRect safeArea) {
    final left = switch (side) {
      JoystickSide.left => safeArea.right - holeDp,
      JoystickSide.right => safeArea.left,
    };
    return ScreenRect(
      left: left,
      top: safeArea.bottom - holeDp,
      right: left + holeDp,
      bottom: safeArea.bottom,
    );
  }

  /// Whether [point] is in the hole, borders included.
  bool contains(ScreenPoint point, JoystickSide side, ScreenRect safeArea) =>
      hole(side, safeArea).contains(point);
}
