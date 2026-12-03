import 'package:freezed_annotation/freezed_annotation.dart';

part 'autosave_state.freezed.dart';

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
@freezed
abstract class AutosaveState with _$AutosaveState {
  /// Creates a state: how the last save went ([status]) and when the last
  /// successful save was done ([lastSavedAt], null if none was).
  const factory AutosaveState({
    @Default(AutosaveStatus.idle) AutosaveStatus status,
    DateTime? lastSavedAt,
  }) = _AutosaveState;
}
