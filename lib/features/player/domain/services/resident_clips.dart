import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';

/// Which clips of the player are always loaded (spec 010, RF-21 and RNF-1).
///
/// Rest, walk and run in the 8 directions, because the player can turn to
/// any of them at any moment; walking without energy takes the place of
/// walking while the switch is on. Every other animation is loaded when it
/// is asked for, only in the direction asked for.
class ResidentClips {
  /// Creates the service.
  const ResidentClips();

  /// The animations always loaded.
  List<PlayerAnimation> animations({required bool tired}) => [
    PlayerAnimation.idle,
    if (tired) PlayerAnimation.walkTired else PlayerAnimation.walk,
    PlayerAnimation.run,
  ];

  /// The clips always loaded: each animation of [animations] in every
  /// direction.
  List<(PlayerAnimation, AnimalFacing)> clips({required bool tired}) => [
    for (final animation in animations(tired: tired))
      for (final facing in AnimalFacing.values) (animation, facing),
  ];

  /// Whether [animation] is always loaded.
  bool isResident(PlayerAnimation animation, {required bool tired}) =>
      animations(tired: tired).contains(animation);
}
