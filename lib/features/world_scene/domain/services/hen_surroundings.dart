import 'package:querencia/features/map/domain/entities/map_point.dart';

/// What a hen needs to know about the world to choose where to walk. The
/// game gives it; the domain does not know how it is worked out.
abstract interface class HenSurroundings {
  /// Whether a hen can stand on [point]: it is on the ground that can be
  /// walked, it is in view, and it is not too near another animal, the
  /// player or an object.
  bool isFreeSpot(MapPoint point);

  /// Whether the straight line from [from] to [to] is free of anything that
  /// a hen cannot cross.
  bool isSegmentFree(MapPoint from, MapPoint to);
}
