import 'package:freezed_annotation/freezed_annotation.dart';

part 'map_point.freezed.dart';

/// A point on the plane of the map, measured in tiles (decimals allowed).
///
/// The logic of the map works in tiles, not in pixels, so it does not depend
/// on the size of the art. The origin is the corner of the map that is at the
/// top of the screen; `x` grows to the lower right and `y` to the lower left.
@freezed
abstract class MapPoint with _$MapPoint {
  /// Creates the point `(x, y)`, in tiles.
  const factory MapPoint({required double x, required double y}) = _MapPoint;

  const MapPoint._();

  /// The origin of the map.
  static const MapPoint zero = MapPoint(x: 0, y: 0);
}
