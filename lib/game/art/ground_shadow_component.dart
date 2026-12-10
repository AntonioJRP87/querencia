import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/game/map/depth_priority.dart';

/// The soft ellipse on the ground under an animal (spec 008, RF-7).
///
/// It is as wide as `widthRatio` of the body and as high as `heightRatio` of
/// the body width, with [opacity], in the dark tone of the palette (never pure
/// black) and with a soft edge. Its position is the point of the ground that
/// it is centred on. It is drawn above the ground and below every actor.
class GroundShadowComponent extends PositionComponent {
  /// Creates the shadow of a body that is [bodyWidth] logical pixels wide.
  GroundShadowComponent({
    required double bodyWidth,
    required double widthRatio,
    required double heightRatio,
    required this.opacity,
  }) : super(
         size: _validWidth(bodyWidth)
             ? Vector2(bodyWidth * widthRatio, bodyWidth * heightRatio)
             : Vector2.zero(),
         anchor: Anchor.center,
         priority: markerPriority,
       );

  /// Deviation of the blur that softens the edge, in logical pixels.
  static const double edgeBlur = 2;

  /// How opaque the shadow is, from 0 to 1.
  final double opacity;

  /// Whether it is drawn: the animal that owns it turns it off when it is
  /// out of the view.
  bool visible = true;

  late final Paint _paint = Paint()
    ..color = AppColors.ink.withValues(alpha: opacity)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, edgeBlur);

  static bool _validWidth(double width) => width.isFinite && width > 0;

  @override
  void render(Canvas canvas) {
    if (!visible || size.x <= 0 || size.y <= 0) return;
    canvas.drawOval(Rect.fromLTWH(0, 0, size.x, size.y), _paint);
  }
}
