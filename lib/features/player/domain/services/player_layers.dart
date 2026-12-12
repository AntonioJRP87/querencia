import 'package:fpdart/fpdart.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';

/// Which layers a clip of the player has (spec 010, RF-5 and RF-13).
///
/// Every clip has the body, the features, the outfit and the hair of the
/// look; an animation with a tool adds the tool in the hand. The list goes in
/// that fixed order: the order to draw them in each frame is given by
/// `LayerOrder`, from the depth of each layer.
class PlayerLayers {
  /// Creates the service.
  const PlayerLayers();

  /// The layers of [spec] for [look], with [tool] in the hand, or the tool by
  /// default of the animation if none is asked for.
  ///
  /// A [tool] that the animation does not use is an [InvalidToolFailure].
  Either<InvalidToolFailure, List<PlayerLayer>> layersFor(
    PlayerLook look,
    PlayerAnimationSpec spec, {
    String? tool,
  }) {
    if (tool != null && !spec.tools.contains(tool)) {
      return left(InvalidToolFailure(spec.animation, tool));
    }
    final inHand = tool ?? spec.defaultTool;
    final silhouette = look.silhouette;
    return right([
      PlayerLayer.body(silhouette),
      PlayerLayer.features(silhouette),
      PlayerLayer.outfit(look.outfit, silhouette),
      PlayerLayer.hair(look.hairstyle, silhouette),
      if (inHand != null) PlayerLayer.tool(inHand),
    ]);
  }
}
