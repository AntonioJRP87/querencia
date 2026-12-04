import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/game/controls/components/contour_target.dart';
import 'package:querencia/game/map/depth_priority.dart';

/// The image of one object of the map (a house, a tree).
///
/// It stands with the bottom centre of its image on the base of the object,
/// which is where Tiled puts the objects of an isometric map, and it is drawn
/// in front of what is higher on the screen than its base.
class MapObjectComponent extends SpriteComponent with ContourTarget {
  /// Creates the component of [object], drawn with [sprite] at [size] logical
  /// pixels, with its base seen at [basePosition].
  MapObjectComponent({
    required this.object,
    required Sprite sprite,
    required Vector2 size,
    required ScreenPoint basePosition,
  }) : super(
         sprite: sprite,
         size: size,
         position: Vector2(basePosition.x, basePosition.y),
         anchor: Anchor.bottomCenter,
         priority: depthPriority(base: object.base, order: object.order),
       );

  /// The object of the map that this component draws.
  final MapObject object;

  static const int _directions = 16;

  /// The silhouette of the whole sprite: the sprite painted in [color] a
  /// little to every side, so that what shows is a line of [outset] pixels
  /// around it.
  @override
  void paintSilhouette(
    Canvas canvas, {
    required double outset,
    required Color color,
  }) {
    final image = sprite;
    if (image == null) return;
    final paint = Paint()
      ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn);
    for (var i = 0; i < _directions; i++) {
      final angle = 2 * math.pi * i / _directions;
      canvas
        ..save()
        ..translate(outset * math.cos(angle), outset * math.sin(angle));
      image.render(canvas, size: size, overridePaint: paint);
      canvas.restore();
    }
  }
}
