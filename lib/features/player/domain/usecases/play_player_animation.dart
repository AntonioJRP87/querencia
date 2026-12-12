import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/player_channel.dart';

/// A request for an animation of the player.
class PlayerAnimationRequest extends Equatable {
  /// Creates the request of [animation].
  const PlayerAnimationRequest({
    required this.animation,
    this.facing,
    this.tool,
  });

  /// The animation.
  final PlayerAnimation animation;

  /// The direction, or null to keep the one the player looks to.
  final AnimalFacing? facing;

  /// The tool, or null for the tool by default of the animation.
  final String? tool;

  @override
  List<Object?> get props => [animation, facing, tool];
}

/// The only way to ask the player for an animation (spec 010, RF-18). Who
/// asks knows nothing of the layers; the ticket says when it starts and when
/// it ends.
///
/// Without an open map with the player it is a [NoPlayerFailure]; a tool
/// that the animation does not use is an [InvalidToolFailure]. An error that
/// the player throws becomes an [UnexpectedFailure].
class PlayPlayerAnimation
    implements UseCase<PlayerAnimationTicket, PlayerAnimationRequest> {
  /// Creates the use case.
  const PlayPlayerAnimation({required this._channel});

  final PlayerChannel _channel;

  @override
  Future<Either<Failure, PlayerAnimationTicket>> call(
    PlayerAnimationRequest params,
  ) async {
    final player = _channel.current;
    if (player == null) return left(const NoPlayerFailure());
    try {
      final spec = player.catalog.specOf(params.animation);
      if (spec == null) {
        return left(
          UnexpectedFailure('The catalog has no ${params.animation.wire}'),
        );
      }
      final tool = params.tool;
      if (tool != null && !spec.tools.contains(tool)) {
        return left(InvalidToolFailure(params.animation, tool));
      }
      return right(
        player.play(
          params.animation,
          facing: params.facing,
          tool: tool ?? spec.defaultTool,
        ),
      );
    } on Object catch (error) {
      return left(
        UnexpectedFailure('The animation of the player failed', cause: error),
      );
    }
  }
}
