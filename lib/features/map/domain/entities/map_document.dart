import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_layer_info.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/entities/walkable_area.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';

export 'package:querencia/features/map/domain/entities/map_layer_info.dart';

part 'map_document.freezed.dart';

/// How the tiles of a map are laid out.
enum MapOrientation {
  /// The isometric view of the game.
  isometric,

  /// Square tiles seen from above.
  orthogonal,

  /// Isometric tiles laid out in staggered rows or columns, which makes the
  /// map a rectangle on the screen.
  staggered,

  /// Any other layout (hexagonal).
  other,
}

/// The axis along which the tiles of a staggered map are shifted.
enum MapStaggerAxis {
  /// Every other row is shifted sideways (the layout of the game).
  rows,

  /// Every other column is shifted up and down.
  columns,
}

/// What was found in the file of a map, before checking whether it is valid.
///
/// The validator reads this and says everything that is wrong with it; the
/// valid ones become a `WorldMap`. Sizes of the tile are the ones written in
/// the file, in pixels.
///
/// [walkableRect] is the rectangle of the walkable zone as it is written in
/// the file, in pixels of the file (the drawing is `renderScale` times
/// smaller on the screen), and [badAlignments] has the names of the tilesets
/// whose objects are aligned in a way that the reader does not know how to
/// place.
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
    MapStaggerAxis? staggerAxis,
    ScreenRect? walkableRect,
    @Default([]) List<String> badAlignments,
  }) = _MapDocument;

  const MapDocument._();

  /// The rectangle that a staggered map is drawn in, in pixels of the screen
  /// with the tile of [rules]: the columns are a tile wide and the rows half a
  /// tile high, and the shift of the rows adds half a tile to the width and
  /// half a row to the height. Null for any other layout.
  ScreenRect? drawingFor(MapRules rules) {
    if (orientation != MapOrientation.staggered) return null;
    final width = rules.tileWidth.toDouble();
    final height = rules.tileHeight.toDouble();
    return ScreenRect(
      left: 0,
      top: 0,
      right: widthInTiles * width + width / 2,
      bottom: (heightInTiles + 1) * height / 2,
    );
  }

  /// The walkable zone of a staggered map, on the screen and on the plane of
  /// the map, as it is with the tile and the scale of [rules]; null if the
  /// file does not have one.
  WalkableArea? walkableAreaFor(MapRules rules) {
    final rect = walkableRect;
    if (rect == null) return null;
    final scale = rules.renderScale.toDouble();
    return WalkableArea.fromScreenRect(
      ScreenRect(
        left: rect.left / scale,
        top: rect.top / scale,
        right: rect.right / scale,
        bottom: rect.bottom / scale,
      ),
      IsometricProjection.forStaggered(rules: rules),
    );
  }

  /// The layer called [name], or null if the file has none.
  MapLayerInfo? layerNamed(String name) {
    for (final layer in layers) {
      if (layer.name == name) return layer;
    }
    return null;
  }
}
