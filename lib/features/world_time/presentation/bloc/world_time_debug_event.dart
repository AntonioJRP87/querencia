import 'package:equatable/equatable.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';

/// What can happen in the section of the world time of the debug menu
/// (spec 009, RF-45 to RF-47).
sealed class WorldTimeDebugEvent extends Equatable {
  const WorldTimeDebugEvent();

  @override
  List<Object?> get props => const [];
}

/// The section was opened: the hemisphere, the region, the time zone and
/// the day of today are read.
class WorldTimeDebugOpened extends WorldTimeDebugEvent {
  /// Creates the event.
  const WorldTimeDebugOpened();
}

/// A second went by with the section visible: the phase of the light and,
/// if the weather day changed, the day are read again.
class WorldTimeDebugRefreshed extends WorldTimeDebugEvent {
  /// Creates the event.
  const WorldTimeDebugRefreshed();
}

/// A preference of hemisphere was chosen; it is saved (RF-46).
class HemispherePreferenceSelected extends WorldTimeDebugEvent {
  /// Creates the event.
  const HemispherePreferenceSelected(this.preference);

  /// The preference chosen.
  final HemispherePreference preference;

  @override
  List<Object?> get props => [preference];
}

/// A weather was forced for what is seen, or the forcing taken away with
/// `null` (RF-47).
class WeatherForced extends WorldTimeDebugEvent {
  /// Creates the event.
  const WeatherForced(this.weather);

  /// The weather forced, if any.
  final Weather? weather;

  @override
  List<Object?> get props => [weather];
}

/// A season was forced for what is seen, or the forcing taken away with
/// `null` (RF-47).
class SeasonForced extends WorldTimeDebugEvent {
  /// Creates the event.
  const SeasonForced(this.season);

  /// The season forced, if any.
  final Season? season;

  @override
  List<Object?> get props => [season];
}
