import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/game/components/pulse_animation.dart';

/// A rounded square, drawn with the canvas and no images, that grows, shrinks
/// and turns around its centre.
///
/// It exists to see that the game is alive and to measure the frame rate: it
/// has no game rules and reads neither data nor the time. It only adds up the
/// time of each frame and asks [pulseFrameAt] how it looks.
class PulseComponent extends PositionComponent {
  /// Creates the pulse as a square of [side] logical pixels.
  PulseComponent({double side = 64})
    : super(size: Vector2.all(side), anchor: Anchor.center);

  final Paint _fill = Paint()..color = AppColors.moss;
  final Paint _border = Paint()
    ..color = AppColors.leather
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;

  double _elapsed = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    final frame = pulseFrameAt(_elapsed);
    scale = Vector2.all(frame.scale);
    angle = frame.angle;
  }

  @override
  void render(Canvas canvas) {
    final shape = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      const Radius.circular(12),
    );
    canvas
      ..drawRRect(shape, _fill)
      ..drawRRect(shape, _border);
  }
}
