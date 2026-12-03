import 'package:equatable/equatable.dart';

/// What the test screen shows.
class HomeTestState extends Equatable {
  /// Creates a state.
  const HomeTestState({
    required this.now,
    this.previousLastPlayedAt,
    this.steps = 0,
    this.wasCapped = false,
    this.clockWentBack = false,
  });

  /// The game time, updated every second.
  final DateTime now;

  /// When the game was last played before this opening, or null if never.
  final DateTime? previousLastPlayedAt;

  /// Simulation steps recovered when the game was opened.
  final int steps;

  /// Whether the absence was longer than the limit and was cut.
  final bool wasCapped;

  /// Whether the device clock was behind the last played time.
  final bool clockWentBack;

  /// The same state with another game time.
  HomeTestState withNow(DateTime now) => HomeTestState(
    now: now,
    previousLastPlayedAt: previousLastPlayedAt,
    steps: steps,
    wasCapped: wasCapped,
    clockWentBack: clockWentBack,
  );

  @override
  List<Object?> get props => [
    now,
    previousLastPlayedAt,
    steps,
    wasCapped,
    clockWentBack,
  ];
}
