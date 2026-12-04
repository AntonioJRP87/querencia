import 'package:freezed_annotation/freezed_annotation.dart';

part 'action_rules.freezed.dart';

/// How far an object can be for the action button to reach it.
enum ActionReach {
  /// Objects of the map: houses, wild objects.
  object,

  /// Animals and the dog.
  animal,
}

/// The action that the button offers for one kind of object: [id] is what is
/// written in the log, and [textKey] is the key of its text in the translation
/// files (the text itself is never here).
@freezed
abstract class ActionDefinition with _$ActionDefinition {
  /// Creates the action of the objects called [objectName] in the map.
  const factory ActionDefinition({
    required String objectName,
    required String id,
    required String textKey,
    required ActionReach reach,
  }) = _ActionDefinition;
}

/// What the button shows when there is nothing in front: its [id] and the key
/// of its text.
@freezed
abstract class ActionLabel with _$ActionLabel {
  /// Creates the label from its two parts.
  const factory ActionLabel({required String id, required String textKey}) =
      _ActionLabel;
}

/// The rules of the action button, read from `assets/data/action_rules.json`.
///
/// Distances are in tiles of the map, `Dp` is logical pixels of the screen and
/// `Milliseconds` is time. The values come from section 12 and 19.5 of the GDD
/// and from the spec 005.
@freezed
abstract class ActionRules with _$ActionRules {
  /// Creates the rules from their values.
  const factory ActionRules({
    /// How far the player reaches an object of the map.
    required double reachTiles,

    /// How far the player reaches an animal or the dog.
    required double animalReachTiles,

    /// Total opening of the cone in front of the player, in degrees.
    required double coneDegrees,

    /// How much nearer another object has to be to take the place of the
    /// target.
    required double switchMarginTiles,

    /// Two distances that differ by less than this are a tie.
    required double tieTiles,

    /// Least time between two changes of the target.
    required int minSwitchMilliseconds,

    /// Radius of the footprint of an object that has no shape of its own.
    required double footprintRadiusTiles,

    /// Tilt of the joystick, from 0 to 1, under which the player does not turn.
    required double facingMinTilt,

    /// Side of the square that is kept for the button.
    required double holeDp,

    /// Diameter of the button.
    required double buttonDp,

    /// Time that the button takes to sink when it is pressed.
    required int pressMilliseconds,

    /// Time that the outline of the target blinks when the button is pressed.
    required int blinkMilliseconds,

    /// Thickness of the outline of the target.
    required double contourDp,

    /// Opacity of the button when there is no target.
    required double idleOpacity,

    /// What the button shows when there is no target.
    required ActionLabel useAction,

    /// The action of each kind of object that has one.
    required List<ActionDefinition> actions,
  }) = _ActionRules;

  const ActionRules._();

  /// The action of the objects called [objectName], or null if they have none.
  ActionDefinition? actionFor(String objectName) {
    for (final action in actions) {
      if (action.objectName == objectName) return action;
    }
    return null;
  }

  /// The reach, in tiles, of [reach].
  double reachFor(ActionReach reach) => switch (reach) {
    ActionReach.object => reachTiles,
    ActionReach.animal => animalReachTiles,
  };
}
