import 'package:equatable/equatable.dart';

/// What can happen while the game starts.
sealed class StartupEvent extends Equatable {
  const StartupEvent();

  @override
  List<Object?> get props => [];
}

/// Start the game: open the local database and the session.
class StartupRequested extends StartupEvent {
  /// Creates the event.
  const StartupRequested();
}
