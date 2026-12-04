import 'dart:ui';

import 'package:flame/components.dart';

/// A component that can say what its silhouette is, so that the golden
/// contour of the action can go round it: the whole sprite of an object, or the
/// body of a provisional actor.
mixin ContourTarget on PositionComponent {
  /// Paints the silhouette in [color], [outset] logical pixels wider than the
  /// component on every side, in its own coordinates (from `(0, 0)` to its
  /// size). The component itself is not painted.
  void paintSilhouette(
    Canvas canvas, {
    required double outset,
    required Color color,
  });
}
