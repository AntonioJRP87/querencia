import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';

/// Which ramp of colour each layer of the player is tinted with (spec 010,
/// RF-14): the body with the one of the skin tone and the hair with the one
/// of the hair colour. The features, the outfit and the tools keep their own
/// colours.
class TintResolver {
  /// Creates the service.
  const TintResolver();

  /// The ramp of [layer] for [look] in [catalog], or `null` if the layer is
  /// not tinted (or the look names a ramp that the catalog does not have).
  ColorRamp? rampFor(
    PlayerLayer layer,
    PlayerLook look,
    PlayerCatalog catalog,
  ) => switch (layer.kind) {
    LayerKind.body => catalog.skinToneRamp(look.skinTone),
    LayerKind.hair => catalog.hairColorRamp(look.hairColor),
    LayerKind.features || LayerKind.outfit || LayerKind.tool => null,
  };
}
