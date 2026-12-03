import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

/// What can happen to the automatic saving of the game.
sealed class AutosaveEvent extends Equatable {
  const AutosaveEvent();

  @override
  List<Object?> get props => [];
}

/// The game is ready: start saving at regular intervals.
class AutosaveStarted extends AutosaveEvent {
  /// Creates the event.
  const AutosaveStarted();
}

/// The saving interval has passed.
class AutosaveTicked extends AutosaveEvent {
  /// Creates the event.
  const AutosaveTicked();
}

/// The app moved to another lifecycle [state] (foreground, background...).
class AppLifecycleChanged extends AutosaveEvent {
  /// Creates the event for [state].
  const AppLifecycleChanged(this.state);

  /// The new lifecycle state of the app.
  final AppLifecycleState state;

  @override
  List<Object?> get props => [state];
}
