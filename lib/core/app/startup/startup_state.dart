import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/time/catch_up.dart';

part 'startup_state.freezed.dart';

/// How far the start of the game has got.
@freezed
sealed class StartupState with _$StartupState {
  /// The game is starting.
  const factory StartupState.inProgress() = StartupInProgress;

  /// The game started: the database is open and the session is opened.
  ///
  /// [catchUp] is the time that passed since the game was last played.
  const factory StartupState.ready(CatchUp catchUp) = StartupReady;

  /// The game could not start and does not go on.
  ///
  /// [failure] is why the game could not start.
  const factory StartupState.failed(Failure failure) = StartupFailed;
}
