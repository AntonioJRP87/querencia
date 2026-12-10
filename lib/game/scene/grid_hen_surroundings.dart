import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/world_scene/domain/services/hen_surroundings.dart';

/// What a hen knows about the ground: which points are free and whether it
/// can go in a straight line between two of them, answered by the grid of the
/// map (spec 008, RF-17, RF-18). A point is visible if the line to it is free.
class GridHenSurroundings implements HenSurroundings {
  /// Creates the surroundings from the grid of the map.
  const GridHenSurroundings(this._grid);

  final NavigationGrid _grid;

  @override
  bool isFreeSpot(MapPoint point) => _grid.isPointFree(point);

  @override
  bool isSegmentFree(MapPoint from, MapPoint to) =>
      _grid.segmentIsFree(from, to);
}
