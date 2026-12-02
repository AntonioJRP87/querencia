import 'package:equatable/equatable.dart';
import 'package:querencia/core/time/time_rules.dart';

/// What the game has to catch up with when it is opened: the time that passed
/// since it was last played, in simulation steps.
class CatchUp extends Equatable {
  /// Creates a result.
  const CatchUp({
    required this.previousLastPlayedAt,
    required this.elapsed,
    required this.steps,
    required this.wasCapped,
    required this.clockWentBack,
  });

  /// The game had never been played: there is nothing to catch up with.
  const CatchUp.none()
    : previousLastPlayedAt = null,
      elapsed = Duration.zero,
      steps = 0,
      wasCapped = false,
      clockWentBack = false;

  /// When the game was last played, or null if it never was.
  final DateTime? previousLastPlayedAt;

  /// Time to simulate, never more than the limit and never negative.
  final Duration elapsed;

  /// Whole simulation steps in [elapsed]; the remainder is dropped.
  final int steps;

  /// Whether the absence was longer than the limit and had to be cut.
  final bool wasCapped;

  /// Whether the device clock is earlier than the last played time.
  final bool clockWentBack;

  @override
  List<Object?> get props => [
    previousLastPlayedAt,
    elapsed,
    steps,
    wasCapped,
    clockWentBack,
  ];
}

/// Calculates what to catch up with when the game is opened at [now].
///
/// A device clock that went back counts as no time at all, so the simulation
/// never goes backwards. A long absence is cut to the limit of [rules].
CatchUp calculateCatchUp(
  DateTime now,
  DateTime? lastPlayedAt,
  TimeRules rules,
) {
  if (lastPlayedAt == null) return const CatchUp.none();

  final raw = now.difference(lastPlayedAt);
  if (raw.isNegative) {
    return CatchUp(
      previousLastPlayedAt: lastPlayedAt,
      elapsed: Duration.zero,
      steps: 0,
      wasCapped: false,
      clockWentBack: true,
    );
  }

  final wasCapped = raw > rules.maxCatchUp;
  final elapsed = wasCapped ? rules.maxCatchUp : raw;
  return CatchUp(
    previousLastPlayedAt: lastPlayedAt,
    elapsed: elapsed,
    steps: elapsed.inMicroseconds ~/ rules.step.inMicroseconds,
    wasCapped: wasCapped,
    clockWentBack: false,
  );
}
