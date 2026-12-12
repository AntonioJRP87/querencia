import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';

/// The order to draw the layers of the player in one frame (spec 010, RF-13).
///
/// The body goes first: the other layers were rendered with the body in front
/// of them cut out, so whatever the body hides is already missing from them.
/// The rest go from the furthest from the camera to the nearest, by the depth
/// that the export gives each layer in each frame; the same depth, or none,
/// goes by the fixed order features, outfit, hair, tool. A layer with nothing
/// to draw in the frame is left out.
class LayerOrder {
  /// Creates the service.
  const LayerOrder();

  static const Map<LayerKind, int> _rank = {
    LayerKind.features: 0,
    LayerKind.outfit: 1,
    LayerKind.hair: 2,
    LayerKind.tool: 3,
  };

  /// The kinds of [frames] in the order to draw them.
  List<LayerKind> orderFor(Map<LayerKind, SpriteFrame> frames) {
    final body = frames[LayerKind.body];
    final rest =
        [
          for (final entry in frames.entries)
            if (entry.key != LayerKind.body && !entry.value.empty) entry,
        ]..sort((a, b) {
          final da = a.value.depth;
          final db = b.value.depth;
          if (da != null && db != null && da != db) return db.compareTo(da);
          return _rank[a.key]!.compareTo(_rank[b.key]!);
        });
    return [
      if (body != null && !body.empty) LayerKind.body,
      for (final entry in rest) entry.key,
    ];
  }
}
