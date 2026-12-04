import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/controls/domain/entities/action_candidate.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/target_state.dart';
import 'package:querencia/features/controls/domain/services/action_target_finder.dart';
import 'package:querencia/features/map/domain/entities/invalid_position_failure.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

/// What `FindActionTarget` needs: where the player is ([player]) and which way
/// it faces ([facing]), the objects with an action ([candidates]), what the
/// last search left ([state]) and the time of the frame ([elapsed], given,
/// never read from a clock).
class FindActionTargetParams extends Equatable {
  /// Creates the request of a search.
  const FindActionTargetParams({
    required this.player,
    required this.facing,
    required this.candidates,
    required this.state,
    required this.elapsed,
  });

  /// Where the player is, in tiles.
  final MapPoint player;

  /// The direction that the player faces (any vector).
  final MapPoint facing;

  /// The objects of the map and the dog that have an action.
  final List<ActionCandidate> candidates;

  /// What the last search left.
  final TargetState state;

  /// The time since the last search.
  final Duration elapsed;

  @override
  List<Object?> get props => [player, facing, candidates, state, elapsed];
}

/// Finds the target of the action button and of the golden contour: one answer
/// for both, so they never disagree. Without candidates there is no target
/// (not an error). Fails with an [InvalidPositionFailure] if the player or the
/// facing is not a number.
class FindActionTarget
    implements UseCase<ActionTargetResult, FindActionTargetParams> {
  /// Creates the use case with the rules of the action.
  FindActionTarget(ActionRules rules) : _finder = ActionTargetFinder(rules);

  final ActionTargetFinder _finder;

  @override
  Future<Either<Failure, ActionTargetResult>> call(
    FindActionTargetParams params,
  ) async {
    for (final point in [params.player, params.facing]) {
      if (!point.x.isFinite || !point.y.isFinite) {
        return left(InvalidPositionFailure(point));
      }
    }
    return right(
      _finder.find(
        player: params.player,
        facing: params.facing,
        candidates: params.candidates,
        state: params.state,
        elapsed: params.elapsed,
      ),
    );
  }
}
