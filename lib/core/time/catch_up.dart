import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/core/time/time_rules.dart';

part 'catch_up.freezed.dart';

/// What the game has to catch up with when it is opened: the time that passed
/// since it was last played, in simulation steps.
///
/// [previousLastPlayedAt] is when the game was last played (null if never);
/// [elapsed] is the time to simulate, never more than the limit and never
/// negative; [steps] are the whole simulation steps in [elapsed] (the
/// remainder is dropped); [wasCapped] says whether the absence was longer than
/// the limit and had to be cut; [clockWentBack] says whether the device clock
/// is earlier than the last played time.
@freezed
abstract class CatchUp with _$CatchUp {
  /// Creates a result.
  const factory CatchUp({
    required DateTime? previousLastPlayedAt,
    required Duration elapsed,
    required int steps,
    required bool wasCapped,
    required bool clockWentBack,
  }) = _CatchUp;

  const CatchUp._();

  /// The game had never been played: there is nothing to catch up with.
  static const none = CatchUp(
    previousLastPlayedAt: null,
    elapsed: Duration.zero,
    steps: 0,
    wasCapped: false,
    clockWentBack: false,
  );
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
  if (lastPlayedAt == null) return CatchUp.none;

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
