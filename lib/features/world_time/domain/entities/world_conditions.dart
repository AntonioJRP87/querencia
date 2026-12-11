import 'package:equatable/equatable.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/light_sample.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_blend.dart';

/// What is seen of the world at one instant (spec 009).
class WorldConditions extends Equatable {
  /// Creates the conditions.
  const WorldConditions({
    required this.date,
    required this.season,
    required this.hemisphere,
    required this.phase,
    required this.light,
    required this.blend,
    required this.weatherDate,
  });

  /// The calendar day of the hour seen.
  final LocalDate date;

  /// The season that is seen.
  final Season season;

  /// The hemisphere used.
  final Hemisphere hemisphere;

  /// The phase of the light.
  final LightPhase phase;

  /// The final light: colour of the phase × intensity × factor of the
  /// weather, with every fade already applied.
  final LightSample light;

  /// The weather that is seen, with its fade.
  final WeatherBlend blend;

  /// The date of the weather day of the instant (it starts at 06:00).
  final LocalDate weatherDate;

  /// The weather of the moment: the new one, if it is fading in.
  Weather get weather => blend.to;

  @override
  List<Object?> get props => [
    date,
    season,
    hemisphere,
    phase,
    light,
    blend,
    weatherDate,
  ];
}
