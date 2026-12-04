import 'package:querencia/features/controls/domain/entities/action_candidate.dart';
import 'package:querencia/features/controls/domain/entities/action_press.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';

/// What the action button does with the fingers that the classifier says are
/// on the interface (the ones that went down inside the hole).
///
/// The first finger counts and the others are ignored while it is down. The
/// action is decided when the finger goes down (the target that was seen then)
/// and done when it rises inside the hole, once: holding it does nothing more.
/// A finger that leaves the hole is discarded; one that comes in sliding never
/// went down here, so it does not press. It does not touch the route, the
/// joystick or the world.
class ActionButtonModel {
  /// Creates the model; [_useAction] is what is done with nothing in front.
  ActionButtonModel(this._useAction);

  final ActionLabel _useAction;

  int? _finger;
  ActionCandidate? _captured;

  /// Whether the button is sunk (a finger is down on it).
  bool get isDown => _finger != null;

  /// A finger went down inside the hole, with [target] being the target that
  /// is seen at that moment. Ignored if another finger is already down.
  void down(int id, {ActionCandidate? target}) {
    if (_finger != null) return;
    _finger = id;
    _captured = target;
  }

  /// The finger [id] moved to [position]. Returns true if it was the one that
  /// counts and it left the [hole]: it is discarded and the button rises.
  bool moved(int id, ScreenPoint position, ScreenRect hole) {
    if (id != _finger || hole.contains(position)) return false;
    _clear();
    return true;
  }

  /// The finger [id] rose at [position]. Returns the press if it was the one
  /// that counts and it rose inside the [hole]; null otherwise.
  ActionPressed? up(int id, ScreenPoint position, ScreenRect hole) {
    if (id != _finger) return null;
    final target = _captured;
    _clear();
    if (!hole.contains(position)) return null;
    return ActionPressed(
      actionId: target?.definition.id ?? _useAction.id,
      target: target,
    );
  }

  /// Everything is cancelled (background, resize, side change, a cancelled
  /// touch): the button rises, with no action and nothing to register.
  void cancel() => _clear();

  void _clear() {
    _finger = null;
    _captured = null;
  }
}
