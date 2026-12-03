import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/map/domain/entities/invalid_position_failure.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';

part 'move_on_map.freezed.dart';

/// What `MoveOnMap` needs: the [map] and the move, from [from] to [to], in
/// tiles.
@freezed
abstract class MoveParams with _$MoveParams {
  /// Creates the request of a move.
  const factory MoveParams({
    required WorldMap map,
    required MapPoint from,
    required MapPoint to,
  }) = _MoveParams;
}

/// Moves an object with a round base over a map: it stops at the blocked
/// zones, slides along them, never goes through one, however far or fast it
/// is asked to go, and stays inside the map.
///
/// It returns where the object ends. The size of its base is the one of the
/// rules of the map.
class MoveOnMap implements UseCase<MapPoint, MoveParams> {
  /// Creates the use case.
  const MoveOnMap({this._resolver = const CollisionResolver()});

  final CollisionResolver _resolver;

  @override
  Future<Either<Failure, MapPoint>> call(MoveParams params) async {
    for (final point in [params.from, params.to]) {
      if (!point.x.isFinite || !point.y.isFinite) {
        return left(InvalidPositionFailure(point));
      }
    }

    final map = params.map;
    return right(
      _resolver.move(
        from: params.from,
        to: params.to,
        radius: map.rules.testObjectRadius,
        shapes: map.collisions,
        width: map.widthInTiles.toDouble(),
        height: map.heightInTiles.toDouble(),
      ),
    );
  }
}
