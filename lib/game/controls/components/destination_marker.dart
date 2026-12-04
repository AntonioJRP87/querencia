import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/game/map/depth_priority.dart';

/// The mark on the ground at the destination of a "tap to go" route, so the
/// player sees where the character is going.
///
/// There is only one, and it is moved or taken away, never added again. It is
/// a ring that is flat on the ground (twice as wide as it is high, as a circle
/// on the ground is seen), just above it and below every object, so a house or
/// the player can stand in front of it. The art is provisional.
class DestinationMarker extends PositionComponent {
  /// Creates the marker, not shown, for a map seen with a projection. Its size
  /// is half a tile, from the tile of the [rules].
  DestinationMarker({
    required MapRules rules,
    required this._projection,
  }) : super(
         size: Vector2(rules.tileWidth / 2, rules.tileHeight / 2),
         anchor: Anchor.center,
         priority: markerPriority,
       );

  static const Color _ringColor = Color(0xFFE0B040);

  final IsometricProjection _projection;
  MapPoint? _destination;

  /// The destination that it marks, or null if it is not shown.
  MapPoint? get destination => _destination;

  /// Whether the marker is shown.
  bool get isShown => _destination != null;

  /// Puts the marker at [destination], in tiles, and shows it.
  void placeAt(MapPoint destination) {
    _destination = destination;
    final screen = _projection.toScreen(destination);
    position = Vector2(screen.x, screen.y);
  }

  /// Takes the marker away.
  void clear() => _destination = null;

  @override
  void render(Canvas canvas) {
    if (!isShown) return;
    final ring = Rect.fromLTWH(0, 0, size.x, size.y).deflate(2);
    canvas
      ..drawOval(
        ring,
        Paint()..color = _ringColor.withValues(alpha: 0.3),
      )
      ..drawOval(
        ring,
        Paint()
          ..color = _ringColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }
}
