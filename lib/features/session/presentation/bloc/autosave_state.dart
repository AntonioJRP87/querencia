import 'package:equatable/equatable.dart';

/// How the last automatic save went.
enum AutosaveStatus {
  /// Nothing has been saved yet.
  idle,

  /// A save is running.
  saving,

  /// The last save worked.
  saved,

  /// The last save failed; the next one tries again.
  failure,
}

/// The state of the automatic saving.
class AutosaveState extends Equatable {
  /// Creates a state.
  const AutosaveState({this.status = AutosaveStatus.idle, this.lastSavedAt});

  /// How the last save went.
  final AutosaveStatus status;

  /// When the last successful save was done, or null if none was.
  final DateTime? lastSavedAt;

  @override
  List<Object?> get props => [status, lastSavedAt];
}
