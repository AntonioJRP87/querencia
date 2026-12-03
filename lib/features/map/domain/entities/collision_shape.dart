import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

part 'collision_shape.freezed.dart';

/// A blocked zone of the map: a polygon, in tiles.
///
/// Rectangles are kept as polygons of four points, so everything that is
/// blocked is treated in the same way.
@freezed
abstract class CollisionShape with _$CollisionShape {
  /// Creates the polygon with the given corners, in order.
  const factory CollisionShape({required List<MapPoint> points}) =
      _CollisionShape;
}
