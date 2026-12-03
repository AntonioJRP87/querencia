import 'package:flutter/widgets.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'autosave_event.freezed.dart';

/// What can happen to the automatic saving of the game.
@freezed
sealed class AutosaveEvent with _$AutosaveEvent {
  /// The game is ready: start saving at regular intervals.
  const factory AutosaveEvent.started() = AutosaveStarted;

  /// Stop saving until the app is opened again.
  ///
  /// Dev tools use it after simulating an absence, so that no save writes the
  /// current time over the time they just moved back.
  const factory AutosaveEvent.suspended() = AutosaveSuspended;

  /// The saving interval has passed.
  const factory AutosaveEvent.ticked() = AutosaveTicked;

  /// The app moved to another lifecycle [state] (foreground, background...).
  const factory AutosaveEvent.lifecycleChanged(AppLifecycleState state) =
      AppLifecycleChanged;
}
