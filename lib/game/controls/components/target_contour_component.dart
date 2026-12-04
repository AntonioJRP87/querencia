import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/game/controls/components/contour_target.dart';

/// The golden contour of the target of the action: one line of [contourDp]
/// around the whole sprite of the object (or the body of the provisional dog),
/// and only around one.
///
/// There is one single component, and it is given the target with [follow]:
/// giving another, or none, takes the previous contour away in that same call,
/// so there are never two. It goes where its target is every frame (the dog
/// moves) and is drawn with the same depth rule as the target: just behind it,
/// so that the line shows round it, and in front of whatever is higher on the
/// screen. When the action is done it blinks for [blinkDuration]: the line is
/// drawn twice as thick, and it is never hidden.
///
/// It reads no clock: the time is the `dt` of [update].
class TargetContourComponent extends PositionComponent {
  /// Creates the contour with a line of [contourDp] logical pixels that
  /// blinks for [blinkDuration].
  TargetContourComponent({
    required this.contourDp,
    required this.blinkDuration,
    this.color = AppColors.gold,
  });

  /// The width of the line, in logical pixels.
  final double contourDp;

  /// How long the blink of an action lasts.
  final Duration blinkDuration;

  /// The colour of the line.
  final Color color;

  ContourTarget? _target;
  Duration _blinkLeft = Duration.zero;

  /// The component that the contour goes round now, or null if there is none.
  ContourTarget? get target => _target;

  /// Whether the contour is blinking.
  bool get isBlinking => _blinkLeft > Duration.zero;

  /// The width that the line has at this moment.
  double get strokeDp => isBlinking ? 2 * contourDp : contourDp;

  /// Goes round [target], and takes away the previous one at once. A null
  /// target leaves no contour.
  void follow(ContourTarget? target) {
    if (!identical(target, _target)) _blinkLeft = Duration.zero;
    _target = target;
    _sync();
  }

  /// The action was done on the target: the contour blinks. Nothing if there
  /// is no target.
  void blink() {
    if (_target == null) return;
    _blinkLeft = blinkDuration;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_blinkLeft > Duration.zero) {
      _blinkLeft -= Duration(
        microseconds: (dt * Duration.microsecondsPerSecond).round(),
      );
      if (_blinkLeft < Duration.zero) _blinkLeft = Duration.zero;
    }
    _sync();
  }

  /// Takes the place, size and depth of the target: just behind it.
  void _sync() {
    final t = _target;
    if (t == null) return;
    position = t.position;
    size = t.size;
    anchor = t.anchor;
    priority = t.priority - 1;
  }

  @override
  void render(Canvas canvas) {
    _target?.paintSilhouette(canvas, outset: strokeDp, color: color);
  }
}
