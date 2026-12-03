import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';

/// Converts between the plane of the map, in tiles, and the isometric view, in
/// logical pixels.
///
/// The origin of the view is the same shift that the Tiled layers of the game
/// use: half a tile of width for every tile of height of the map, so that the
/// whole map is on the right of the origin.
class IsometricProjection {
  /// Creates the projection of a map [mapHeightInTiles] tiles high whose
  /// logical tile is [tileWidth] × [tileHeight] pixels.
  const IsometricProjection({
    required this.tileWidth,
    required this.tileHeight,
    required int mapHeightInTiles,
  }) : originX = mapHeightInTiles * tileWidth / 2;

  /// Creates the projection with the origin of the map at [originX] pixels
  /// from the left of the drawing.
  const IsometricProjection.withOrigin({
    required this.tileWidth,
    required this.tileHeight,
    required this.originX,
  });

  /// Creates the projection of a map [heightInTiles] tiles high with the tile
  /// of [rules].
  factory IsometricProjection.forMap({
    required MapRules rules,
    required int heightInTiles,
  }) => IsometricProjection(
    tileWidth: rules.tileWidth.toDouble(),
    tileHeight: rules.tileHeight.toDouble(),
    mapHeightInTiles: heightInTiles,
  );

  /// Creates the projection of a staggered map with the tile of [rules].
  ///
  /// A staggered map is the same tiling as an isometric one, cut into a
  /// rectangle, and its drawing starts at the origin: so the origin of the map
  /// is at the top left corner of the drawing, and points of the map that are
  /// inside the drawing can have a negative `y`.
  factory IsometricProjection.forStaggered({required MapRules rules}) =>
      IsometricProjection.withOrigin(
        tileWidth: rules.tileWidth.toDouble(),
        tileHeight: rules.tileHeight.toDouble(),
        originX: 0,
      );

  /// Width of the logical tile, in pixels.
  final double tileWidth;

  /// Height of the logical tile, in pixels.
  final double tileHeight;

  /// Where the origin of the map is seen, in pixels from the left of the
  /// drawing; the origin is at the top of the drawing.
  final double originX;

  /// Where the point of the map [tile] is seen.
  ScreenPoint toScreen(MapPoint tile) => ScreenPoint(
    x: (tile.x - tile.y) * tileWidth / 2 + originX,
    y: (tile.x + tile.y) * tileHeight / 2,
  );

  /// The point of the map that is seen at [screen].
  MapPoint toMap(ScreenPoint screen) {
    final shifted = screen.x - originX;
    return MapPoint(
      x: shifted / tileWidth + screen.y / tileHeight,
      y: screen.y / tileHeight - shifted / tileWidth,
    );
  }
}
