import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/game/map/depth_priority.dart';

/// The object that is dragged over the map to try it: a provisional capsule,
/// 1.5 tiles high with a base of `testObjectBaseTiles` tiles.
///
/// Its position is its [base], where it touches the ground. Every time the base
/// changes it is seen in its new place and its drawing priority is worked out
/// again, so it goes in front of or behind the objects of the map.
class TestObjectComponent extends PositionComponent {
  /// Creates the object at `base`, with the size that [rules] say.
  ///
  /// `order` is the one that makes it win a tie of depth: the number of
  /// objects of the map, which is above all of theirs.
  TestObjectComponent({
    required this._base,
    required MapRules rules,
    required this._projection,
    required this._order,
  }) : super(
         size: Vector2(
           rules.testObjectBaseTiles * rules.tileWidth / 2,
           _heightInTiles * rules.tileHeight,
         ),
         anchor: Anchor.bottomCenter,
       ) {
    _place();
  }

  static const double _heightInTiles = 1.5;

  static final Paint _bodyPaint = Paint()..color = const Color(0xFF3F6FA8);
  static final Paint _lightPaint = Paint()..color = const Color(0x55FFFFFF);

  final IsometricProjection _projection;
  final int _order;
  MapPoint _base;

  /// Where the object touches the ground, in tiles.
  MapPoint get base => _base;

  set base(MapPoint value) {
    _base = value;
    _place();
  }

  void _place() {
    final screen = _projection.toScreen(_base);
    position = Vector2(screen.x, screen.y);
    priority = depthPriority(base: _base, order: _order);
  }

  @override
  void render(Canvas canvas) {
    final radius = Radius.circular(size.x / 2);
    final body = RRect.fromRectAndRadius(size.toRect(), radius);
    canvas
      ..drawRRect(body, _bodyPaint)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.x * 0.2,
            size.y * 0.1,
            size.x * 0.25,
            size.y * 0.5,
          ),
          Radius.circular(size.x * 0.12),
        ),
        _lightPaint,
      );
  }
}
