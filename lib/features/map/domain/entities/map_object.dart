import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

part 'map_object.freezed.dart';

/// Something that stands on the map, such as a house or a tree.
///
/// Its [base] is where it touches the ground, in tiles: it decides where the
/// object is and how close to the camera it is. [order] is its position in the
/// layer of objects of the file, so that two objects that stand at the same
/// depth are always drawn in the same order. Its [footprint] is what it
/// occupies on the ground, in tiles: the shape of the layer of collisions that
/// has its name and starts at its base, or null if it has none.
@freezed
abstract class MapObject with _$MapObject {
  /// Creates an object. [graphicId] says which image draws it, and is null if
  /// the object has none (which the validator reports).
  const factory MapObject({
    required int id,
    required String name,
    required MapPoint base,
    required int order,
    int? graphicId,
    CollisionShape? footprint,
  }) = _MapObject;
}
