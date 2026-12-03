import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

part 'map_bounds.freezed.dart';

/// A rectangle on the plane of the map, in tiles, with its sides along the
/// axes of the map: the limits that an object cannot cross.
@freezed
abstract class MapBounds with _$MapBounds {
  /// Creates the rectangle from `x0` to `x1` and from `y0` to `y1`.
  const factory MapBounds({
    required double x0,
    required double y0,
    required double x1,
    required double y1,
  }) = _MapBounds;

  const MapBounds._();

  /// Size along `x`, in tiles.
  double get width => x1 - x0;

  /// Size along `y`, in tiles.
  double get height => y1 - y0;

  /// Whether [point] is inside the rectangle or on one of its sides.
  bool contains(MapPoint point) =>
      point.x >= x0 && point.x <= x1 && point.y >= y0 && point.y <= y1;
}
