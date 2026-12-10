import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/game/controls/components/ground_actor_component.dart';

/// The shape of the body of a provisional actor.
enum ActorShape {
  /// Tall, with the top and the bottom round: a person.
  capsule,

  /// A box with round corners, wider than it is high: an animal.
  rounded,
}

/// The warning mark painted across a provisional actor, so that nobody takes
/// it for a final character.
enum ProvisionalMark {
  /// Yellow and black stripes on the slant.
  diagonalStripes,

  /// Yellow and black checks.
  checks,
}

/// A stand-in for a character that does not exist yet: a coloured body with a
/// warning mark on it. The player and the dog of the test map are two of them,
/// and they are replaced by the real ones.
abstract class ProvisionalActorComponent extends GroundActorComponent {
  /// Creates an actor with its base at [base], of [size] logical pixels.
  ProvisionalActorComponent({
    required super.base,
    required super.projection,
    required super.order,
    required Vector2 size,
  }) : super(size: size, anchor: Anchor.bottomCenter);

  static const Color _stripeColor = Color(0xFFF2C230);
  static const Color _darkColor = Color(0xFF2B2B2B);

  /// The colour of the body.
  Color get bodyColor;

  /// The shape of the body.
  ActorShape get shape;

  /// The warning mark across the body.
  ProvisionalMark get mark;

  RRect get _body {
    final radius = switch (shape) {
      ActorShape.capsule => Radius.circular(size.x / 2),
      ActorShape.rounded => Radius.circular(size.y / 3),
    };
    return RRect.fromRectAndRadius(size.toRect(), radius);
  }

  /// The silhouette of the body, [outset] pixels wider.
  @override
  void paintSilhouette(
    Canvas canvas, {
    required double outset,
    required Color color,
  }) => canvas.drawRRect(_body.inflate(outset), Paint()..color = color);

  @override
  void render(Canvas canvas) {
    final body = _body;
    canvas
      ..drawRRect(body, Paint()..color = bodyColor)
      ..save()
      ..clipRRect(body);
    _paintMark(canvas);
    canvas
      ..restore()
      ..drawRRect(
        body.deflate(0.5),
        Paint()
          ..color = _darkColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
  }

  void _paintMark(Canvas canvas) {
    final band = Rect.fromLTWH(0, size.y * 0.38, size.x, size.y * 0.3);
    canvas
      ..save()
      ..clipRect(band)
      ..drawRect(band, Paint()..color = _stripeColor);
    final dark = Paint()..color = _darkColor;
    switch (mark) {
      case ProvisionalMark.diagonalStripes:
        // Stripes on the slant, as wide as they are apart.
        final step = size.x / 2;
        final stripe = Paint()
          ..color = _darkColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = step / 2;
        for (var x = -band.height; x < size.x + band.height; x += step) {
          canvas.drawLine(
            Offset(x, band.bottom),
            Offset(x + band.height, band.top),
            stripe,
          );
        }
      case ProvisionalMark.checks:
        final square = band.height / 2;
        var row = 0;
        for (var y = band.top; y < band.bottom; y += square) {
          var column = row % 2;
          for (var x = column * square; x < size.x; x += 2 * square) {
            canvas.drawRect(Rect.fromLTWH(x, y, square, square), dark);
          }
          column++;
          row++;
        }
    }
    canvas.restore();
  }
}
