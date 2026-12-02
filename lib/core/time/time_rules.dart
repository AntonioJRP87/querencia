import 'package:equatable/equatable.dart';

/// The time rules of the game, read from `assets/data/time_rules.json`.
class TimeRules extends Equatable {
  /// Creates the rules from their values.
  const TimeRules({
    required this.stepMinutes,
    required this.maxCatchUpDays,
    required this.autosaveSeconds,
  });

  /// Reads the rules from decoded JSON.
  ///
  /// Throws a [FormatException] if a value is missing, is not an integer or
  /// is not positive.
  factory TimeRules.fromJson(Map<String, Object?> json) => TimeRules(
    stepMinutes: _positiveInt(json, 'stepMinutes'),
    maxCatchUpDays: _positiveInt(json, 'maxCatchUpDays'),
    autosaveSeconds: _positiveInt(json, 'autosaveSeconds'),
  );

  /// Length of a simulation step, in minutes.
  final int stepMinutes;

  /// Most days simulated in one opening of the game.
  final int maxCatchUpDays;

  /// Seconds between two automatic saves.
  final int autosaveSeconds;

  /// Length of a simulation step.
  Duration get step => Duration(minutes: stepMinutes);

  /// Longest absence that is simulated.
  Duration get maxCatchUp => Duration(days: maxCatchUpDays);

  /// Time between two automatic saves.
  Duration get autosaveInterval => Duration(seconds: autosaveSeconds);

  @override
  List<Object?> get props => [stepMinutes, maxCatchUpDays, autosaveSeconds];
}

int _positiveInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int && value > 0) return value;
  throw FormatException('"$key" must be a positive integer', value);
}
