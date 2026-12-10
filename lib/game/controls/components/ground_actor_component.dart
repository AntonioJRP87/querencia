import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/game/controls/components/contour_target.dart';
import 'package:querencia/game/map/depth_priority.dart';

/// What every character of the map has in common, provisional or real: it
/// stands on a point of the ground, the [base], seen with the projection of
/// the map, and its drawing priority is the one of that base, as for the
/// objects of the map: it goes behind what is lower on the screen and in front
/// of what is higher. [order] breaks a tie of height, always in the same way.
abstract class GroundActorComponent extends PositionComponent
    with ContourTarget {
  /// Creates an actor with its base at [base].
  GroundActorComponent({
    required this._base,
    required this._projection,
    required this.order,
    super.size,
    super.anchor,
  }) {
    _place();
  }

  final IsometricProjection _projection;

  /// The projection of the map that puts the base on the screen.
  @protected
  IsometricProjection get projection => _projection;

  /// What breaks a tie of height with another object.
  final int order;

  MapPoint _base;
  int _tieRank = 0;

  /// Where the actor touches the ground, in tiles.
  MapPoint get base => _base;

  set base(MapPoint value) {
    _base = value;
    _place();
  }

  /// How far behind the others this actor goes among the ones that tie with
  /// it in height: 0 for the one that goes behind. It is added to [order].
  int get tieRank => _tieRank;

  set tieRank(int value) {
    if (value == _tieRank) return;
    _tieRank = value;
    _place();
  }

  void _place() {
    final screen = _projection.toScreen(_base);
    position = Vector2(screen.x, screen.y);
    priority = depthPriority(base: _base, order: order + _tieRank);
  }
}
