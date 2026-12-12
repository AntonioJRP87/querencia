import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';
import 'package:querencia/features/player/domain/player_channel.dart';

/// Asks the player of the open map for a new look (spec 010, RF-23 and
/// RF-25).
///
/// If the art of the new look fails, the player keeps the old one and the
/// failure names the layer. Without an open map with the player it is a
/// [NoPlayerFailure]; an error that the player throws becomes an
/// [UnexpectedFailure].
class ChangePlayerLook implements UseCase<Unit, PlayerLook> {
  /// Creates the use case.
  const ChangePlayerLook({required this._channel});

  final PlayerChannel _channel;

  @override
  Future<Either<Failure, Unit>> call(PlayerLook params) async {
    final player = _channel.current;
    if (player == null) return left(const NoPlayerFailure());
    try {
      return await player.changeLook(params);
    } on Object catch (error) {
      return left(
        UnexpectedFailure('The look of the player failed', cause: error),
      );
    }
  }
}
