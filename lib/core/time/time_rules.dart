import 'package:freezed_annotation/freezed_annotation.dart';

part 'time_rules.freezed.dart';

/// The time rules of the game, read from `assets/data/time_rules.json`.
///
/// [stepMinutes] is the length of a simulation step, in minutes;
/// [maxCatchUpDays] the most days simulated in one opening of the game;
/// [autosaveSeconds] the seconds between two automatic saves.
@Freezed(fromJson: false, toJson: false)
abstract class TimeRules with _$TimeRules {
  /// Creates the rules from their values.
  const factory TimeRules({
    required int stepMinutes,
    required int maxCatchUpDays,
    required int autosaveSeconds,
  }) = _TimeRules;

  /// Reads the rules from decoded JSON.
  ///
  /// Throws a [FormatException] if a value is missing, is not an integer or
  /// is not positive.
  factory TimeRules.fromJson(Map<String, Object?> json) => TimeRules(
    stepMinutes: _positiveInt(json, 'stepMinutes'),
    maxCatchUpDays: _positiveInt(json, 'maxCatchUpDays'),
    autosaveSeconds: _positiveInt(json, 'autosaveSeconds'),
  );

  const TimeRules._();

  /// Length of a simulation step.
  Duration get step => Duration(minutes: stepMinutes);

  /// Longest absence that is simulated.
  Duration get maxCatchUp => Duration(days: maxCatchUpDays);

  /// Time between two automatic saves.
  Duration get autosaveInterval => Duration(seconds: autosaveSeconds);
}

int _positiveInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int && value > 0) return value;
  throw FormatException('"$key" must be a positive integer', value);
}
