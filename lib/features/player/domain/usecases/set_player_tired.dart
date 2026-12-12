import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/player_channel.dart';

/// The switch «without energy» (spec 010, RF-19 and RF-24): true makes the
/// player walk without energy, false walk as usual.
///
/// Without an open map with the player it is a [NoPlayerFailure]; an error
/// that the player throws becomes an [UnexpectedFailure].
class SetPlayerTired implements UseCase<Unit, bool> {
  /// Creates the use case.
  const SetPlayerTired({required this._channel});

  final PlayerChannel _channel;

  @override
  Future<Either<Failure, Unit>> call(bool params) async {
    final player = _channel.current;
    if (player == null) return left(const NoPlayerFailure());
    try {
      player.setTired(tired: params);
      return right(unit);
    } on Object catch (error) {
      return left(
        UnexpectedFailure('The energy of the player failed', cause: error),
      );
    }
  }
}
