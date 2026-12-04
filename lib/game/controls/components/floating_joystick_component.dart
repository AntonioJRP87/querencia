import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/features/controls/domain/entities/joystick_reading.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/services/joystick_model.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';

/// The floating joystick, drawn over the world (in the viewport of the camera,
/// so it does not move with it and its units are the dp of the canvas).
///
/// At rest it is faint in the corner of its side, inside the safe zone, which
/// leaves the other corner free for the action button. When a finger holds or
/// drags in its zone it appears, whole, centred where the finger went down (or
/// as near to that as keeps the whole base inside the safe zone), and the thumb
/// follows the finger without leaving the base. When the finger is lifted it
/// goes back to rest.
///
/// It only knows where things are and what the finger says: what the player
/// does with it is decided by whoever reads [reading].
class FloatingJoystickComponent extends PositionComponent {
  /// Creates the joystick on a side, at rest, inside a safe area.
  FloatingJoystickComponent({
    required JoystickModel model,
    required this._side,
    required this._safeArea,
  }) : _model = model,
       super(size: Vector2.all(model.baseDiameter), anchor: Anchor.center) {
    _rest();
  }

  final JoystickModel _model;
  JoystickSide _side;
  ScreenRect _safeArea;

  bool _shown = false;
  ScreenPoint _touch = const ScreenPoint(x: 0, y: 0);
  ScreenPoint _finger = const ScreenPoint(x: 0, y: 0);
  JoystickReading _reading = const JoystickReading(
    thumbOffset: ScreenPoint(x: 0, y: 0),
    direction: ScreenPoint(x: 0, y: 0),
    tilt: 0,
  );

  /// The diameter of the thumb, in dp.
  double get thumbDiameter => _model.thumbDiameter;

  /// The side of the screen where the joystick is.
  JoystickSide get side => _side;

  /// Moves the joystick to [value]. If a finger is using it, it waits until
  /// the finger is lifted.
  set side(JoystickSide value) {
    _side = value;
    if (!_shown) _rest();
  }

  /// Whether a finger is using the joystick.
  bool get isShown => _shown;

  /// How opaque it is: full while it is used, faint at rest.
  double get opacity => _model.opacity(shown: _shown);

  /// What the finger says: the thumb, the direction and the tilt.
  JoystickReading get reading => _reading;

  /// Where the thumb is, from the centre of the base.
  ScreenPoint get thumbOffset => _reading.thumbOffset;

  /// The area of the screen that it has to stay inside has changed (the canvas
  /// did). At rest it goes to its corner; in use it stays, as near to where it
  /// was as the new area lets it.
  void layout(ScreenRect safeArea) {
    _safeArea = safeArea;
    if (_shown) {
      _centreOn(_touch);
    } else {
      _rest();
    }
  }

  /// A finger went down at [origin] and is [offset] from it: the joystick
  /// appears.
  void show({required ScreenPoint origin, required ScreenPoint offset}) {
    _shown = true;
    _touch = origin;
    _finger = ScreenPoint(x: origin.x + offset.x, y: origin.y + offset.y);
    _centreOn(origin);
  }

  /// The finger that is the joystick is now [offset] from where it went down.
  void move({required ScreenPoint offset}) {
    if (!_shown) return;
    _finger = ScreenPoint(x: _touch.x + offset.x, y: _touch.y + offset.y);
    _read();
  }

  /// The finger was lifted: the joystick goes back to rest.
  void release() {
    _shown = false;
    _rest();
  }

  void _centreOn(ScreenPoint touch) {
    final centre = _model.originFor(touch, _safeArea);
    position = Vector2(centre.x, centre.y);
    _read();
  }

  void _rest() {
    final centre = _model.restCenter(_side, _safeArea);
    position = Vector2(centre.x, centre.y);
    _finger = centre;
    _read();
  }

  /// The finger measured from the centre that the base really has, which is
  /// not the touch when the base was moved to keep it inside the safe zone.
  void _read() {
    _reading = _model.read(
      ScreenPoint(x: _finger.x - position.x, y: _finger.y - position.y),
    );
  }

  @override
  void render(Canvas canvas) {
    final centre = Offset(size.x / 2, size.y / 2);
    final shown = opacity;
    canvas
      ..drawCircle(
        centre,
        size.x / 2,
        Paint()..color = AppColors.woodLight.withValues(alpha: 0.55 * shown),
      )
      ..drawCircle(
        centre,
        size.x / 2 - 1.5,
        Paint()
          ..color = AppColors.leather.withValues(alpha: 0.9 * shown)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    final thumb = centre + Offset(thumbOffset.x, thumbOffset.y);
    canvas
      ..drawCircle(
        thumb,
        thumbDiameter / 2,
        Paint()..color = AppColors.leather.withValues(alpha: 0.9 * shown),
      )
      ..drawCircle(
        thumb,
        thumbDiameter / 2 - 1,
        Paint()
          ..color = AppColors.paper.withValues(alpha: shown)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }
}
