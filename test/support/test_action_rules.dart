import 'package:querencia/features/controls/domain/entities/action_rules.dart';

/// The rules of the action button as `action_rules.json` has them, for tests
/// that need a value and do not read the file.
const ActionRules testActionRules = ActionRules(
  reachTiles: 1.5,
  animalReachTiles: 2,
  coneDegrees: 90,
  switchMarginTiles: 0.25,
  tieTiles: 0.05,
  minSwitchMilliseconds: 150,
  footprintRadiusTiles: 0.5,
  facingMinTilt: 0.1,
  holeDp: 96,
  buttonDp: 88,
  pressMilliseconds: 80,
  blinkMilliseconds: 150,
  contourDp: 2,
  idleOpacity: 0.5,
  useAction: ActionLabel(id: 'use', textKey: 'actionUse'),
  actions: [
    ActionDefinition(
      objectName: 'casa',
      id: 'enter',
      textKey: 'actionEnter',
      reach: ActionReach.object,
    ),
  ],
);
