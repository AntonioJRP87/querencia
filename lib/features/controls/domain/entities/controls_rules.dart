import 'package:freezed_annotation/freezed_annotation.dart';

part 'controls_rules.freezed.dart';

/// The rules of the controls, read from `assets/data/controls_rules.json`.
///
/// Sizes with `Dp` are in logical pixels of the screen, distances and speeds
/// with `Tiles` are in tiles of the map, and the `Seconds` and `Milliseconds`
/// are time. The values come from sections 12 and 19.5 of the GDD, and from
/// the starting values of the prototype.
@freezed
abstract class ControlsRules with _$ControlsRules {
  /// Creates the rules from their values.
  const factory ControlsRules({
    /// Diameter of the base of the joystick.
    required double joystickBaseDp,

    /// Diameter of the thumb of the joystick.
    required double joystickThumbDp,

    /// Opacity of the joystick at rest, from above 0 up to 1.
    required double joystickRestOpacity,

    /// Side of the corner zone where the joystick rests (and the one on the
    /// other side that is kept for the action button).
    required double restZoneDp,

    /// Time that a finger must be down to count as a hold.
    required int holdMilliseconds,

    /// How far a finger can move and still count as a short tap.
    required double tapSlopDp,

    /// Tilt of the joystick, from above 0 up to 1, from which the player
    /// runs.
    required double runTiltThreshold,

    /// Speed of the player walking.
    required double walkTilesPerSecond,

    /// Speed of the player running.
    required double runTilesPerSecond,

    /// Speed of the player walking without energy (spec 010, RF-4): 0.6 of
    /// walking, and never faster than it.
    required double walkTiredTilesPerSecond,

    /// Side of a cell of the grid where paths are searched.
    required double pathCellTiles,

    /// Time without progress after which a route is given up.
    required double stuckSeconds,

    /// Nearest the test dog stays to the player.
    required double dogMinTiles,

    /// Furthest the test dog stays from the player.
    required double dogMaxTiles,

    /// Speed of the test dog.
    required double dogTilesPerSecond,

    /// Time between two searches of the path of the test dog.
    required double dogRepathSeconds,
  }) = _ControlsRules;
}
