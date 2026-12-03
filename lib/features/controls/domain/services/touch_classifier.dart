import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/touch_event.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';

/// Tells what a finger on the screen means: a short tap to go somewhere, the
/// joystick, or nothing.
///
/// - A finger lifted **before** the time to hold, and never further than the
///   distance of a tap from where it went down, is a **short tap**. Exactly
///   the time to hold is already a hold, and exactly the distance of a tap is
///   still a tap.
/// - A finger that goes down in the zone of the joystick and is held for the
///   time, or dragged further than the distance of a tap, **shows the
///   joystick**, centred where the finger went down. From then on the finger
///   is the joystick until it is lifted, wherever it goes.
/// - A finger that goes down outside that zone is only ever a short tap: if it
///   is held or dragged it is ignored, and the joystick does not appear.
/// - Only one finger is followed at a time. Any other is ignored until the
///   first one is lifted, even in the zone of the joystick.
///
/// It does not read any clock: it is given the time of each step with [tick],
/// so the game gives it the time of its frames and the tests give it the time
/// they want. It is not thread safe and keeps the state of one finger.
class TouchClassifier {
  /// Creates a classifier with the rules of the controls.
  TouchClassifier(this._rules);

  final ControlsRules _rules;

  _Phase _phase = _Phase.free;
  int _id = 0;
  bool _inZone = false;
  ScreenPoint _origin = const ScreenPoint(x: 0, y: 0);
  ScreenPoint _last = const ScreenPoint(x: 0, y: 0);
  Duration _elapsed = Duration.zero;

  Duration get _hold => Duration(milliseconds: _rules.holdMilliseconds);

  /// Whether a finger is being followed, in any way.
  bool get hasFinger => _phase != _Phase.free;

  /// Whether the followed finger is the joystick.
  bool get joystickShown => _phase == _Phase.joystick;

  /// A finger [id] went down at [position]. [inZone] says whether that is the
  /// lower half of the side of the joystick.
  TouchEvent? down({
    required int id,
    required ScreenPoint position,
    required bool inZone,
  }) {
    if (_phase != _Phase.free) return const TouchEvent.ignored();
    _phase = _Phase.deciding;
    _id = id;
    _inZone = inZone;
    _origin = position;
    _last = position;
    _elapsed = Duration.zero;
    return null;
  }

  /// [dt] has passed. A finger that was held for the time to hold shows the
  /// joystick. A step that is not above 0 does not count.
  TouchEvent? tick(Duration dt) {
    if (_phase != _Phase.deciding || dt <= Duration.zero) return null;
    _elapsed += dt;
    if (_inZone && _elapsed >= _hold) {
      _phase = _Phase.joystick;
      return TouchEvent.joystickShown(origin: _origin, offset: _offset(_last));
    }
    return null;
  }

  /// The finger [id] moved to [position].
  TouchEvent? move({required int id, required ScreenPoint position}) {
    if (_phase == _Phase.free || id != _id) return const TouchEvent.ignored();
    _last = position;
    switch (_phase) {
      case _Phase.deciding:
        if (!_farFromOrigin(position)) return null;
        if (_inZone) {
          _phase = _Phase.joystick;
          return TouchEvent.joystickShown(
            origin: _origin,
            offset: _offset(position),
          );
        }
        _phase = _Phase.ignoring;
        return const TouchEvent.ignored();
      case _Phase.joystick:
        return TouchEvent.joystickMoved(offset: _offset(position));
      case _Phase.ignoring:
      case _Phase.free:
        return const TouchEvent.ignored();
    }
  }

  /// The finger [id] was lifted.
  TouchEvent? up(int id) {
    if (_phase == _Phase.free || id != _id) return const TouchEvent.ignored();
    final phase = _phase;
    _phase = _Phase.free;
    switch (phase) {
      case _Phase.deciding:
        final isShort = _elapsed < _hold && !_farFromOrigin(_last);
        return isShort
            ? TouchEvent.shortTap(position: _origin)
            : const TouchEvent.ignored();
      case _Phase.joystick:
        return const TouchEvent.joystickReleased();
      case _Phase.ignoring:
      case _Phase.free:
        return const TouchEvent.ignored();
    }
  }

  /// The touch was cancelled (the system took it, or the app went to the
  /// background): the classifier forgets the finger. If it was the joystick,
  /// the joystick is released.
  TouchEvent? cancel() {
    final wasJoystick = _phase == _Phase.joystick;
    _phase = _Phase.free;
    return wasJoystick ? const TouchEvent.joystickReleased() : null;
  }

  ScreenPoint _offset(ScreenPoint position) =>
      ScreenPoint(x: position.x - _origin.x, y: position.y - _origin.y);

  /// Whether [position] is further from where the finger went down than the
  /// distance of a tap, in a straight line.
  bool _farFromOrigin(ScreenPoint position) {
    final dx = position.x - _origin.x;
    final dy = position.y - _origin.y;
    return dx * dx + dy * dy > _rules.tapSlopDp * _rules.tapSlopDp;
  }
}

enum _Phase { free, deciding, joystick, ignoring }
