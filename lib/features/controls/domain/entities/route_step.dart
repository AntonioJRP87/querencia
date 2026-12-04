import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

part 'route_step.freezed.dart';

/// What a step along a route says: where to go now, what is left of the route
/// and whether the end has been reached.
@freezed
abstract class RouteStep with _$RouteStep {
  /// Creates a step.
  const factory RouteStep({
    /// The place to go to in this step. It is never beyond a point of the
    /// route, so a straight move to it never cuts a corner.
    required MapPoint target,

    /// The points of the route that are still to be reached, in order.
    required List<MapPoint> remaining,

    /// Whether the end of the route is [target] (or the route had nothing to
    /// walk to).
    required bool arrived,
  }) = _RouteStep;
}
