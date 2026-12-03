import 'package:equatable/equatable.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/time/catch_up.dart';

/// How far the start of the game has got.
sealed class StartupState extends Equatable {
  const StartupState();

  @override
  List<Object?> get props => [];
}

/// The game is starting.
class StartupInProgress extends StartupState {
  /// Creates the state.
  const StartupInProgress();
}

/// The game started: the database is open and the session is opened.
class StartupReady extends StartupState {
  /// Creates the state with what there is to [catchUp] with.
  const StartupReady(this.catchUp);

  /// Time that passed since the game was last played.
  final CatchUp catchUp;

  @override
  List<Object?> get props => [catchUp];
}

/// The game could not start and does not go on.
class StartupFailed extends StartupState {
  /// Creates the state with the [failure] that stopped the start.
  const StartupFailed(this.failure);

  /// Why the game could not start.
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
