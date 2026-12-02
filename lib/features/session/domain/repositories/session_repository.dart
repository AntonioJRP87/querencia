import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/session/domain/entities/dev_time_state.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';

/// Where the game keeps what it remembers between two sessions.
abstract interface class SessionRepository {
  /// The last played time and whether a game is saved.
  Future<Either<Failure, SessionSnapshot>> getSnapshot();

  /// Stores [time] as the last time the game was played.
  Future<Either<Failure, Unit>> saveLastPlayedAt(DateTime time);

  /// The accelerated time of the dev tools.
  Future<Either<Failure, DevTimeState>> getDevTimeState();

  /// Stores the accelerated time of the dev tools.
  Future<Either<Failure, Unit>> saveDevTimeState(DevTimeState state);
}
