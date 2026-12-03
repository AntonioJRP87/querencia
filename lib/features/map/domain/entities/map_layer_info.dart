import 'package:freezed_annotation/freezed_annotation.dart';

part 'map_layer_info.freezed.dart';

/// What a layer of the map holds.
enum MapLayerKind {
  /// A layer of tiles, such as the ground.
  tiles,

  /// A layer of objects: things that stand on the map, points and shapes.
  objects,

  /// Any other kind of layer (images, groups).
  other,
}

/// A layer found in the file of the map.
@freezed
abstract class MapLayerInfo with _$MapLayerInfo {
  /// Creates the description of a layer.
  const factory MapLayerInfo({
    required String name,
    required MapLayerKind kind,
  }) = _MapLayerInfo;
}
