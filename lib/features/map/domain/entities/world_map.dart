import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';

part 'world_map.freezed.dart';

/// A map that has been checked and is ready for the game: what is drawn, what
/// blocks and where the test object starts, all in tiles.
@freezed
abstract class WorldMap with _$WorldMap {
  /// Creates a map. [start] is where the test object begins, if the map says.
  const factory WorldMap({
    required String fileName,
    required int widthInTiles,
    required int heightInTiles,
    required MapRules rules,
    required List<MapObject> objects,
    required List<CollisionShape> collisions,
    MapPoint? start,
  }) = _WorldMap;
}
