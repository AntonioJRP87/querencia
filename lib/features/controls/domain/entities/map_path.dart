import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

part 'map_path.freezed.dart';

/// The way to a place, as the player is going to walk it.
@freezed
abstract class MapPath with _$MapPath {
  /// Creates a path: the points to go through, in order, and the place where
  /// it ends.
  const factory MapPath({
    /// The points to walk to, the last being the [destination]; empty if the
    /// object is already there.
    required List<MapPoint> waypoints,

    /// Where the path ends: not always the place that was touched, but the
    /// free place that the object can reach and is nearest to it.
    required MapPoint destination,
  }) = _MapPath;
}
