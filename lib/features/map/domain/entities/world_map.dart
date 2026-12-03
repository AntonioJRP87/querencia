import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/walkable_area.dart';

part 'world_map.freezed.dart';

/// A map that has been checked and is ready for the game: what is drawn, what
/// blocks and where the test object starts, all in tiles.
///
/// Objects stay inside [bounds] and out of the [blockedZones]. A map that has a
/// [walkable] zone is only walkable there; one that does not is walkable
/// everywhere.
@freezed
abstract class WorldMap with _$WorldMap {
  /// Creates a map. [start] is where the test object begins, if the map says,
  /// and [walkable] is the part where objects can move, if it is not all.
  const factory WorldMap({
    required String fileName,
    required int widthInTiles,
    required int heightInTiles,
    required MapRules rules,
    required List<MapObject> objects,
    required List<CollisionShape> collisions,
    MapPoint? start,
    WalkableArea? walkable,
  }) = _WorldMap;

  const WorldMap._();

  /// The limits that an object cannot cross, in tiles: the box of the
  /// walkable zone, or the whole map if it has none.
  MapBounds get bounds =>
      walkable?.bounds ??
      MapBounds(
        x0: 0,
        y0: 0,
        x1: widthInTiles.toDouble(),
        y1: heightInTiles.toDouble(),
      );

  /// What blocks an object: the zones of the file and, if the map has a
  /// walkable zone, the triangles that keep objects inside it.
  List<CollisionShape> get blockedZones {
    final zone = walkable;
    return zone == null
        ? collisions
        : [...collisions, ...zone.blockedTriangles];
  }
}
