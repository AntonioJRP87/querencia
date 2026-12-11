import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/light_sample.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/weather_blend.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_conditions.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/day_light.dart';
import 'package:querencia/features/world_time/domain/services/season_calendar.dart';
import 'package:querencia/features/world_time/domain/services/weather_timeline.dart';

/// What is seen of the world at an instant: it joins the calendar, the
/// light of the day, the fade of the season, the weather and its factor
/// (spec 009, RF-3, RF-8, RF-13 to RF-18, RF-47, plan 4.4).
///
/// It is a function of the hour seen and of the weather days given: it
/// keeps nothing between calls. Each transition is worked out on its own
/// and their results are multiplied (RF-18).
class WorldConditionsModel {
  /// Creates the model with the [rules], already checked.
  WorldConditionsModel(this.rules)
    : calendar = SeasonCalendar(rules.seasons.northStarts),
      dayLight = DayLight(rules.light),
      timeline = WeatherTimeline(rules.weather);

  /// The rules.
  final WorldTimeRules rules;

  /// When each season starts.
  final SeasonCalendar calendar;

  /// The light through the day.
  final DayLight dayLight;

  /// Which weather is seen at each instant.
  final WeatherTimeline timeline;

  /// The conditions at [now] in [hemisphere]. [today] is the weather day of
  /// [now] (see [WeatherTimeline.weatherDateOf]) and [previous] the one
  /// before it, if it is known.
  WorldConditions at(
    DateTime now,
    Hemisphere hemisphere, {
    required WeatherDay today,
    required WeatherDay? previous,
    WorldOverrides overrides = WorldOverrides.none,
  }) {
    final date = LocalDate.of(now);
    final minute = timeline.elapsedMinutes(now, date);
    final season = overrides.season ?? calendar.seasonOf(date, hemisphere);

    var light = dayLight.sampleAt(minute, season);
    final seasonFade = rules.light.seasonFadeMinutes;
    if (overrides.season == null && minute < seasonFade) {
      final before = calendar.seasonOf(date.previous, hemisphere);
      if (before != season) {
        light = LightSample.lerp(
          dayLight.sampleAt(minute, before),
          light,
          minute / seasonFade,
        );
      }
    }

    final forced = overrides.weather;
    final blend = forced != null
        ? WeatherBlend.still(forced)
        : timeline.blendAt(now, today: today, previous: previous);
    final factors = rules.weather.factors;
    final from = factors[blend.from] ?? 1;
    final to = factors[blend.to] ?? 1;
    final factor = from + (to - from) * blend.progress;

    return WorldConditions(
      date: date,
      season: season,
      hemisphere: hemisphere,
      phase: dayLight.phaseAt(minute, season),
      light: light.scaled(factor),
      blend: blend,
      weatherDate: today.date,
    );
  }
}
