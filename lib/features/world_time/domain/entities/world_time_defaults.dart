import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// The rules used for a part of `world_time.json` that is wrong (spec 009,
/// RF-43).
///
/// They are fixed in the code on purpose: an exception, approved for spec
/// 009, to the rule that game rules live in the data. Each part only stands in
/// for its own part of the file:
/// - seasons: the dates of the north of the GDD and no country in the south;
/// - light: neutral (white at intensity 1) at every hour, without fades;
/// - weather: always sunny, never changes, does not dim the light;
/// - effects: nothing is drawn.
abstract final class WorldTimeDefaults {
  /// The seasons by default.
  static const SeasonRules seasons = SeasonRules(
    northStarts: {
      Season.spring: MonthDay(3, 20),
      Season.summer: MonthDay(6, 21),
      Season.autumn: MonthDay(9, 23),
      Season.winter: MonthDay(12, 21),
    },
    southCountries: {},
  );

  static const LightPoint _neutral = LightPoint(rgb: 0xFFFFFF, intensity: 1);

  // The hours do not matter: every point of the day is the same light.
  static const SeasonLight _neutralSeason = SeasonLight(
    sunriseMinute: 7 * 60,
    sunsetMinute: 20 * 60,
    night: _neutral,
    dawn: _neutral,
    day: _neutral,
    dusk: _neutral,
  );

  /// The light by default.
  static const LightRules light = LightRules(
    transitionMinutes: 60,
    seasonFadeMinutes: 0,
    returnFadeSeconds: 0,
    bySeason: {
      Season.spring: _neutralSeason,
      Season.summer: _neutralSeason,
      Season.autumn: _neutralSeason,
      Season.winter: _neutralSeason,
    },
  );

  static const SeasonWeather _sunny = SeasonWeather(
    changeProbability: 0,
    probabilities: {Weather.sunny: 1},
  );

  /// The weather by default.
  static const WeatherRules weather = WeatherRules(
    fadeMinutes: 10,
    changeFromMinute: 10 * 60,
    changeToMinute: 20 * 60,
    factors: {
      Weather.sunny: 1,
      Weather.cloudy: 1,
      Weather.rain: 1,
      Weather.storm: 1,
      Weather.snow: 1,
      Weather.fog: 1,
    },
    bySeason: {
      Season.spring: _sunny,
      Season.summer: _sunny,
      Season.autumn: _sunny,
      Season.winter: _sunny,
    },
  );

  static const RainEffect _noRain = RainEffect(
    count: 0,
    speedDp: 0,
    angleDegrees: 0,
    opacity: 0,
    rgb: 0xFFFFFF,
  );

  /// The effects by default.
  static const EffectRules effects = EffectRules(
    rain: _noRain,
    storm: _noRain,
    flash: FlashRules(minSeconds: 8, maxSeconds: 25, durationMs: 0, boost: 0),
    snow: SnowEffect(
      count: 0,
      speedDp: 0,
      swayDp: 0,
      opacity: 0,
      rgb: 0xFFFFFF,
    ),
    fog: FogEffect(rgb: 0xFFFFFF, opacity: 0, bandOpacity: 0, bandSpeedDp: 0),
  );

  /// All the rules by default.
  static const WorldTimeRules rules = WorldTimeRules(
    seasons: seasons,
    light: light,
    weather: weather,
    effects: effects,
  );
}
