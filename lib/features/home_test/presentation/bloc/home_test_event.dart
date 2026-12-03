import 'package:equatable/equatable.dart';
import 'package:querencia/core/time/catch_up.dart';

/// What can happen on the test screen.
sealed class HomeTestEvent extends Equatable {
  const HomeTestEvent();

  @override
  List<Object?> get props => [];
}

/// The screen opened: show what was recovered when the game started and start
/// updating the game time.
class HomeTestStarted extends HomeTestEvent {
  /// Creates the event with what there was to [catchUp] with.
  const HomeTestStarted(this.catchUp);

  /// Time that passed since the game was last played.
  final CatchUp catchUp;

  @override
  List<Object?> get props => [catchUp];
}

/// A second passed: read the game time again.
class HomeTestTicked extends HomeTestEvent {
  /// Creates the event.
  const HomeTestTicked();
}
