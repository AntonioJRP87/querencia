import 'dart:typed_data';
import 'dart:ui';

/// A rectangle drawn on a [RecordingCanvas].
class DrawnRect {
  /// Records the [rect] and a copy of what matters of its [paint].
  DrawnRect(this.rect, Paint paint)
    : color = paint.color,
      blendMode = paint.blendMode,
      hasShader = paint.shader != null;

  /// The rectangle.
  final Rect rect;

  /// The colour of the paint.
  final Color color;

  /// How it is blended.
  final BlendMode blendMode;

  /// Whether it is painted with a shader (a gradient).
  final bool hasShader;
}

/// A set of points drawn on a [RecordingCanvas].
class DrawnPoints {
  /// Records the [points] and a copy of what matters of its [paint].
  DrawnPoints(this.mode, Float32List points, Paint paint)
    : points = Float32List.fromList(points),
      color = paint.color,
      strokeWidth = paint.strokeWidth;

  /// How the points are joined.
  final PointMode mode;

  /// The coordinates, x and y one after the other.
  final Float32List points;

  /// The colour of the paint.
  final Color color;

  /// The width of the lines.
  final double strokeWidth;
}

/// A [Canvas] for the tests that keeps what is drawn on it instead of
/// drawing it. Only what the components of the world time use is kept;
/// anything else is an error, so a test does not miss a drawing.
class RecordingCanvas implements Canvas {
  /// The rectangles, in order.
  final List<DrawnRect> rects = [];

  /// The sets of points, in order.
  final List<DrawnPoints> points = [];

  /// Forgets what was drawn.
  void clear() {
    rects.clear();
    points.clear();
  }

  @override
  void drawRect(Rect rect, Paint paint) => rects.add(DrawnRect(rect, paint));

  @override
  void drawRawPoints(PointMode pointMode, Float32List points, Paint paint) =>
      this.points.add(DrawnPoints(pointMode, points, paint));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('RecordingCanvas: ${invocation.memberName}');
}
