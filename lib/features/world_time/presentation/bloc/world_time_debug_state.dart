import 'package:equatable/equatable.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/services/season_calendar.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';

/// What the section of the world time of the debug menu shows.
sealed class WorldTimeDebugState extends Equatable {
  const WorldTimeDebugState();

  @override
  List<Object?> get props => const [];
}

/// The section is being read.
class WorldTimeDebugLoading extends WorldTimeDebugState {
  /// Creates the state.
  const WorldTimeDebugLoading();
}

/// The season, the sun and the phase of the light of now, from the calendar
/// and the clock (not from what is forced).
class WorldTimeDebugConditions extends Equatable {
  /// Creates the conditions.
  const WorldTimeDebugConditions({
    required this.season,
    required this.sunriseMinute,
    required this.sunsetMinute,
    required this.phase,
  });

  /// The season of today, with its first and last day.
  final SeasonBounds season;

  /// Minute of the day of the sunrise of today.
  final int sunriseMinute;

  /// Minute of the day of the sunset of today.
  final int sunsetMinute;

  /// The phase of the light of now.
  final LightPhase phase;

  @override
  List<Object?> get props => [season, sunriseMinute, sunsetMinute, phase];
}

/// Everything that the section shows (RF-45) and what is forced (RF-47).
class WorldTimeDebugReady extends WorldTimeDebugState {
  /// Creates the state.
  const WorldTimeDebugReady({
    required this.info,
    required this.timeZone,
    required this.todayDay,
    required this.isResolved,
    required this.conditions,
    required this.overrides,
    this.failed = false,
  });

  /// The preference of hemisphere, the hemisphere in use and the region of
  /// the device.
  final HemisphereInfo info;

  /// The name of the time zone of the clock, as it is.
  final String timeZone;

  /// The weather day of now, if it could be had.
  final WeatherDay? todayDay;

  /// Whether the weather day of now is resolved (stored).
  final bool isResolved;

  /// The season, the sun and the phase of the light.
  final WorldTimeDebugConditions conditions;

  /// The weather and the season forced for what is seen. Only here: they
  /// are not saved (RF-47).
  final WorldOverrides overrides;

  /// Whether the last change could not be saved.
  final bool failed;

  /// A copy with the fields given changed.
  WorldTimeDebugReady copyWith({
    HemisphereInfo? info,
    String? timeZone,
    WeatherDay? Function()? todayDay,
    bool? isResolved,
    WorldTimeDebugConditions? conditions,
    WorldOverrides? overrides,
    bool? failed,
  }) => WorldTimeDebugReady(
    info: info ?? this.info,
    timeZone: timeZone ?? this.timeZone,
    todayDay: todayDay != null ? todayDay() : this.todayDay,
    isResolved: isResolved ?? this.isResolved,
    conditions: conditions ?? this.conditions,
    overrides: overrides ?? this.overrides,
    failed: failed ?? this.failed,
  );

  @override
  List<Object?> get props => [
    info,
    timeZone,
    todayDay,
    isResolved,
    conditions,
    overrides,
    failed,
  ];
}
