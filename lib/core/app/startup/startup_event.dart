import 'package:freezed_annotation/freezed_annotation.dart';

part 'startup_event.freezed.dart';

/// What can happen while the game starts.
@freezed
sealed class StartupEvent with _$StartupEvent {
  /// Start the game: open the local database and the session.
  const factory StartupEvent.requested() = StartupRequested;
}
