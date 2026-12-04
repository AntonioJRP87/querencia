import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/entities/walkable_area.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';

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
  /// [drawing] is the rectangle that a staggered map is drawn in, in pixels of
  /// the screen; an isometric map has none.
  const factory WorldMap({
    required String fileName,
    required int widthInTiles,
    required int heightInTiles,
    required MapRules rules,
    required List<MapObject> objects,
    required List<CollisionShape> collisions,
    MapPoint? start,
    WalkableArea? walkable,
    ScreenRect? drawing,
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

  /// Whether [point] is on the map: in the rectangle of an isometric map, or
  /// in the drawing of a staggered one. The border that objects cannot walk
  /// on is part of the map.
  bool contains(MapPoint point) {
    final area = drawing;
    if (area == null) {
      return point.x >= 0 &&
          point.y >= 0 &&
          point.x <= widthInTiles &&
          point.y <= heightInTiles;
    }
    return area.contains(
      IsometricProjection.forStaggered(rules: rules).toScreen(point),
    );
  }

  /// What blocks an object: the zones of the file and, if the map has a
  /// walkable zone, the triangles that keep objects inside it.
  List<CollisionShape> get blockedZones {
    final zone = walkable;
    return zone == null
        ? collisions
        : [...collisions, ...zone.blockedTriangles];
  }
}
