import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_layer_info.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

export 'package:querencia/features/map/domain/entities/map_layer_info.dart';

part 'map_document.freezed.dart';

/// How the tiles of a map are laid out.
enum MapOrientation {
  /// The isometric view of the game.
  isometric,

  /// Square tiles seen from above.
  orthogonal,

  /// Any other layout (staggered, hexagonal).
  other,
}

/// What was found in the file of a map, before checking whether it is valid.
///
/// The validator reads this and says everything that is wrong with it; the
/// valid ones become a `WorldMap`. Sizes of the tile are the ones written in
/// the file, in pixels.
@freezed
abstract class MapDocument with _$MapDocument {
  /// Creates the description of a map file.
  const factory MapDocument({
    required String fileName,
    required MapOrientation orientation,
    required int tileWidth,
    required int tileHeight,
    required int widthInTiles,
    required int heightInTiles,
    required List<MapLayerInfo> layers,
    required List<MapObject> objects,
    required List<CollisionShape> collisions,
    @Default([]) List<String> missingImages,
    MapPoint? start,
  }) = _MapDocument;

  const MapDocument._();

  /// The layer called [name], or null if the file has none.
  MapLayerInfo? layerNamed(String name) {
    for (final layer in layers) {
      if (layer.name == name) return layer;
    }
    return null;
  }
}
