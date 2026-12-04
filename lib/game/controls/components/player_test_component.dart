import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/game/controls/components/provisional_actor_component.dart';

/// The player of the test map: a blue capsule with diagonal warning stripes,
/// one and a half tiles high and as wide as the base of the test object.
///
/// It stands in for the real player until it exists.
class PlayerTestComponent extends ProvisionalActorComponent {
  /// Creates the test player with its base at [base]. Its size comes from the
  /// [rules] of the map, and [order] is the one that makes it win a tie of
  /// height: after the objects of the map.
  PlayerTestComponent({
    required super.base,
    required MapRules rules,
    required super.projection,
    required super.order,
  }) : super(
         size: Vector2(
           rules.testObjectBaseTiles * rules.tileWidth / 2,
           1.5 * rules.tileHeight,
         ),
       );

  @override
  Color get bodyColor => const Color(0xFF3F6FA8);

  @override
  ActorShape get shape => ActorShape.capsule;

  @override
  ProvisionalMark get mark => ProvisionalMark.diagonalStripes;
}
