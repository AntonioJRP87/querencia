import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_test_state.freezed.dart';

/// What the test screen shows.
@freezed
abstract class HomeTestState with _$HomeTestState {
  /// Creates a state.
  ///
  /// [now] is the game time, updated every second; [previousLastPlayedAt] is
  /// when the game was last played before this opening (null if never);
  /// [steps] are the simulation steps recovered when the game was opened;
  /// [wasCapped] says whether the absence was longer than the limit and was
  /// cut; [clockWentBack] says whether the device clock was behind the last
  /// played time.
  const factory HomeTestState({
    required DateTime now,
    DateTime? previousLastPlayedAt,
    @Default(0) int steps,
    @Default(false) bool wasCapped,
    @Default(false) bool clockWentBack,
  }) = _HomeTestState;
}
