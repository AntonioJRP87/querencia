import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/game/controls/components/provisional_actor_component.dart';

/// The dog of the test map: an orange box with round corners, lower than the
/// player and wider than it is high, with yellow and black checks.
///
/// It stands in for the real dog until it exists, and it has no behaviour of
/// its own: it only follows the player.
class DogTestComponent extends ProvisionalActorComponent {
  /// Creates the test dog with its base at [base]. Its size comes from the
  /// [rules] of the map, and [order] is the one after the objects of the map
  /// and the player.
  DogTestComponent({
    required super.base,
    required MapRules rules,
    required super.projection,
    required super.order,
  }) : super(
         size: Vector2(
           1.6 * rules.testObjectBaseTiles * rules.tileWidth / 2,
           0.75 * rules.tileHeight,
         ),
       );

  @override
  Color get bodyColor => const Color(0xFFD9822B);

  @override
  ActorShape get shape => ActorShape.rounded;

  @override
  ProvisionalMark get mark => ProvisionalMark.checks;
}
