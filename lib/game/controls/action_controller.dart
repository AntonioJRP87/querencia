import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/controls/domain/entities/action_candidate.dart';
import 'package:querencia/features/controls/domain/entities/action_press.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/services/action_button_model.dart';
import 'package:querencia/features/controls/domain/services/action_zone.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/game/controls/components/action_button_component.dart';
import 'package:querencia/game/controls/components/contour_target.dart';
import 'package:querencia/game/controls/components/target_contour_component.dart';

/// Joins what the action button is made of: the model that says what a finger
/// on it means, the button and the contour that are drawn, and the log.
///
/// It is a plain helper of the game, not a component. The game gives it the
/// fingers that the classifier says are on the interface and the target that it
/// has worked out; the button and the contour are changed together, in the same
/// call, so they never disagree.
///
/// Pressing the button does not move the player, cancel a route or touch the
/// joystick: this class knows nothing about them.
class ActionController {
  /// Creates the controller for [rules], with the texts that each action
  /// shows (by its text key; the key itself if one is missing). Presses are
  /// written to the logger at the debug level.
  ActionController({
    required ActionRules rules,
    required Map<String, String> texts,
    this._logger,
  }) : _rules = rules,
       _texts = texts,
       _zone = ActionZone(rules.holeDp),
       _model = ActionButtonModel(rules.useAction),
       button = ActionButtonComponent(
         diameter: rules.buttonDp,
         idleOpacity: rules.idleOpacity,
         pressDuration: Duration(milliseconds: rules.pressMilliseconds),
         actionId: rules.useAction.id,
         text: texts[rules.useAction.textKey] ?? rules.useAction.textKey,
       ),
       contour = TargetContourComponent(
         contourDp: rules.contourDp,
         blinkDuration: Duration(milliseconds: rules.blinkMilliseconds),
       );

  final ActionRules _rules;
  final AppLogger? _logger;
  final ActionZone _zone;
  final ActionButtonModel _model;

  Map<String, String> _texts;
  ActionCandidate? _target;
  JoystickSide _side = JoystickSide.left;
  ScreenRect _safeArea = const ScreenRect(left: 0, top: 0, right: 0, bottom: 0);

  /// The button, to be added to the viewport.
  final ActionButtonComponent button;

  /// The contour, to be added to the world.
  final TargetContourComponent contour;

  /// The target that the button would act on now, or null.
  ActionCandidate? get target => _target;

  /// The hole where the button is, for the side and area it was laid out for.
  ScreenRect get hole => _zone.hole(_side, _safeArea);

  /// Whether [point] is in the hole of the button (borders included).
  bool contains(ScreenPoint point, JoystickSide side, ScreenRect safeArea) =>
      _zone.contains(point, side, safeArea);

  /// Puts the button in the hole for a joystick on [side] inside [safeArea]. A
  /// press in progress is cancelled: the hole is not where it was.
  void layout(JoystickSide side, ScreenRect safeArea) {
    _side = side;
    _safeArea = safeArea;
    button.layout(hole);
    cancel();
  }

  /// Gives the translated texts (the language changed): the button shows the
  /// new one at once.
  void setTexts(Map<String, String> texts) {
    _texts = texts;
    _show();
  }

  /// The target is now [candidate] (null: nothing in front), whose silhouette
  /// is [silhouette]. Button and contour change in this same call.
  void setTarget(ActionCandidate? candidate, [ContourTarget? silhouette]) {
    _target = candidate;
    contour.follow(candidate == null ? null : silhouette);
    _show();
  }

  void _show() {
    final candidate = _target;
    final label = candidate?.definition;
    final key = label?.textKey ?? _rules.useAction.textKey;
    button.showAction(
      actionId: label?.id ?? _rules.useAction.id,
      text: _texts[key] ?? key,
      hasTarget: candidate != null,
    );
  }

  /// A finger went down in the hole: the button sinks, and the target that is
  /// seen now is the one the action will be on.
  void down(int id) {
    final was = _model.isDown;
    _model.down(id, target: _target);
    if (!was && _model.isDown) button.press();
  }

  /// A finger of the interface moved. One that leaves the hole is discarded.
  void moved(int id, ScreenPoint position) {
    if (_model.moved(id, position, hole)) button.release();
  }

  /// A finger of the interface was lifted. Inside the hole it does the action:
  /// the contour blinks and the press is written to the log.
  void up(int id, ScreenPoint position) {
    final pressed = _model.up(id, position, hole);
    if (pressed == null) {
      if (!_model.isDown) button.release();
      return;
    }
    button.release();
    _done(pressed);
  }

  void _done(ActionPressed pressed) {
    if (pressed.target != null) contour.blink();
    _logger?.debug(
      'action=${pressed.actionId} target=${pressed.target?.id ?? 'none'}',
    );
  }

  /// Everything is cancelled (background, a new size, a new side, a cancelled
  /// touch): the button rises, with no action and nothing in the log.
  void cancel() {
    _model.cancel();
    button.release();
  }
}
