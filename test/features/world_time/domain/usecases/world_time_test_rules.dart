import 'package:querencia/core/time/time_rules.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// Rules for the tests of the use cases: each season has a single weather,
/// so the season used for a day shows in its weather (spring rain, summer
/// sunny, autumn fog, winter snow), and Argentina is in the south.
final WorldTimeRules testWorldTimeRules = WorldTimeRules(
  seasons: SeasonRules(
    northStarts: WorldTimeDefaults.seasons.northStarts,
    southCountries: const {'AR'},
  ),
  light: WorldTimeDefaults.light,
  weather: WeatherRules(
    fadeMinutes: 10,
    changeFromMinute: 600,
    changeToMinute: 1200,
    factors: WorldTimeDefaults.weather.factors,
    bySeason: {
      for (final (season, weather) in [
        (Season.spring, Weather.rain),
        (Season.summer, Weather.sunny),
        (Season.autumn, Weather.fog),
        (Season.winter, Weather.snow),
      ])
        season: SeasonWeather(
          changeProbability: 0,
          probabilities: {weather: 1},
        ),
    },
  ),
  effects: WorldTimeDefaults.effects,
);

/// The time rules of spec 001b: 60 days at most.
const TimeRules testTimeRules = TimeRules(
  stepMinutes: 15,
  maxCatchUpDays: 60,
  autosaveSeconds: 30,
);
