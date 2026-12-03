import 'package:freezed_annotation/freezed_annotation.dart';

part 'map_rules.freezed.dart';

/// The rules of the isometric map, read from `assets/data/map_rules.json`.
///
/// [tileWidth] and [tileHeight] are the size of the logical tile in pixels
/// (128 × 64). The art, and the file of the map made in Tiled, are
/// [renderScale] times bigger (256 × 128). [testObjectBaseTiles] is how wide,
/// in tiles, is the base of the test object. [cameraMarginTiles] is how far,
/// in heights of the tile, the edge of the camera stays from the walkable
/// zone of a map (the border that the camera may show).
@freezed
abstract class MapRules with _$MapRules {
  /// Creates the rules from their values.
  const factory MapRules({
    required int tileWidth,
    required int tileHeight,
    required int renderScale,
    required double testObjectBaseTiles,
    required double cameraMarginTiles,
  }) = _MapRules;

  const MapRules._();

  /// Width of the tile in the file of the map and in the art, in pixels.
  int get fileTileWidth => tileWidth * renderScale;

  /// Height of the tile in the file of the map and in the art, in pixels.
  int get fileTileHeight => tileHeight * renderScale;

  /// Margin between the walkable zone and the edge of the camera, in pixels.
  double get cameraMarginPx => cameraMarginTiles * tileHeight;

  /// Radius of the base of the test object, in tiles.
  double get testObjectRadius => testObjectBaseTiles / 2;
}
