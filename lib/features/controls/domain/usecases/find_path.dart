import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/map_path.dart';
import 'package:querencia/features/controls/domain/entities/path_failures.dart';
import 'package:querencia/features/controls/domain/services/destination_resolver.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/map/domain/entities/invalid_position_failure.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';

part 'find_path.freezed.dart';

/// What `FindPath` needs: the [map], where the object is ([from]), what was
/// touched ([tapped]) and, if an object of the map was touched, its base.
@freezed
abstract class FindPathParams with _$FindPathParams {
  /// Creates the request of a path, all in tiles.
  const factory FindPathParams({
    required WorldMap map,
    required MapPoint from,
    required MapPoint tapped,
    MapPoint? tappedObjectBase,
  }) = _FindPathParams;
}

/// Finds the path that the player walks when a place of the map is touched,
/// with the destination that the player really goes to (see
/// [DestinationResolver]).
///
/// Fails with an [OutsideMapFailure] if the touch is outside the map (it is
/// ignored, not an error), with a [NoPathFailure] if there is no place to go
/// and with an [InvalidPositionFailure] if a point is not a number.
///
/// The grid of cells that the search needs is made once for a map and kept for
/// the next ones: it is the same while the same map is given, and made again
/// for another.
class FindPath implements UseCase<MapPath, FindPathParams> {
  /// Creates the use case with the rules of the controls.
  FindPath(this._rules, {this._resolver = const DestinationResolver()});

  final ControlsRules _rules;
  final DestinationResolver _resolver;

  WorldMap? _gridMap;
  NavigationGrid? _grid;

  @override
  Future<Either<Failure, MapPath>> call(FindPathParams params) async {
    for (final point in [
      params.from,
      params.tapped,
      ?params.tappedObjectBase,
    ]) {
      if (!point.x.isFinite || !point.y.isFinite) {
        return left(InvalidPositionFailure(point));
      }
    }

    final map = params.map;
    if (!map.contains(params.tapped)) {
      return left(OutsideMapFailure(params.tapped));
    }

    final path = _resolver.resolve(
      grid: _gridOf(map),
      zones: map.blockedZones,
      from: params.from,
      tapped: params.tapped,
      objectBase: params.tappedObjectBase,
    );
    if (path == null) {
      return left(NoPathFailure(from: params.from, tapped: params.tapped));
    }
    return right(path);
  }

  NavigationGrid _gridOf(WorldMap map) {
    if (_grid == null || !identical(_gridMap, map)) {
      _grid = NavigationGrid.forMap(map, _rules);
      _gridMap = map;
    }
    return _grid!;
  }
}
