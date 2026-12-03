import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/core/time/catch_up.dart';

part 'home_test_event.freezed.dart';

/// What can happen on the test screen.
@freezed
sealed class HomeTestEvent with _$HomeTestEvent {
  /// The screen opened: show what was recovered when the game started and
  /// start updating the game time.
  ///
  /// [catchUp] is the time that passed since the game was last played.
  const factory HomeTestEvent.started(CatchUp catchUp) = HomeTestStarted;

  /// A second passed: read the game time again.
  const factory HomeTestEvent.ticked() = HomeTestTicked;
}
