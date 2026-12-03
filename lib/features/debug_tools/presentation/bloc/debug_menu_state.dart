import 'package:freezed_annotation/freezed_annotation.dart';

part 'debug_menu_state.freezed.dart';

/// What the debug menu shows.
@freezed
abstract class DebugMenuState with _$DebugMenuState {
  /// Creates a state: the [speed] the game time runs at, whether an
  /// [absenceSimulated] is waiting for the app to be reopened and whether the
  /// last action [failed].
  const factory DebugMenuState({
    @Default(1) int speed,
    @Default(false) bool absenceSimulated,
    @Default(false) bool failed,
  }) = _DebugMenuState;
}
