import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';

part 'walkable_area.freezed.dart';

/// The part of a map where objects can move: a rectangle of the screen.
///
/// A rectangle of the screen is a turned rectangle on the plane of the map,
/// so the logic of the map (which works with the axes of the map) sees it as
/// its four corners [a], [b], [c] and [d], in tiles, going round from the top
/// left of the screen. Their box is [bounds], and what is in the box but out
/// of the zone is filled by the [blockedTriangles], so that the objects stay
/// inside the zone with the same rules that keep them out of any other
/// blocked zone.
@freezed
abstract class WalkableArea with _$WalkableArea {
  /// Creates the zone from the rectangle of the screen and its four corners,
  /// in tiles. [WalkableArea.fromScreenRect] works the corners out.
  const factory WalkableArea({
    required ScreenRect screenRect,
    required MapPoint a,
    required MapPoint b,
    required MapPoint c,
    required MapPoint d,
  }) = _WalkableArea;

  /// Creates the zone of [rect] on a map seen with [projection].
  factory WalkableArea.fromScreenRect(
    ScreenRect rect,
    IsometricProjection projection,
  ) => WalkableArea(
    screenRect: rect,
    a: projection.toMap(ScreenPoint(x: rect.left, y: rect.top)),
    b: projection.toMap(ScreenPoint(x: rect.right, y: rect.top)),
    c: projection.toMap(ScreenPoint(x: rect.right, y: rect.bottom)),
    d: projection.toMap(ScreenPoint(x: rect.left, y: rect.bottom)),
  );

  const WalkableArea._();

  /// The box of the four corners, in tiles. The corner [a] touches its side
  /// `x0`, [b] its side `y0`, [c] its side `x1` and [d] its side `y1`.
  MapBounds get bounds => MapBounds(x0: a.x, y0: b.y, x1: c.x, y1: d.y);

  /// The four triangles that fill the box outside the zone, one in each
  /// corner of the box.
  List<CollisionShape> get blockedTriangles {
    final box = bounds;
    return [
      CollisionShape(
        points: [
          MapPoint(x: box.x0, y: box.y0),
          b,
          a,
        ],
      ),
      CollisionShape(
        points: [
          MapPoint(x: box.x1, y: box.y0),
          c,
          b,
        ],
      ),
      CollisionShape(
        points: [
          MapPoint(x: box.x1, y: box.y1),
          d,
          c,
        ],
      ),
      CollisionShape(
        points: [
          MapPoint(x: box.x0, y: box.y1),
          a,
          d,
        ],
      ),
    ];
  }
}
