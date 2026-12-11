import 'package:equatable/equatable.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';

/// The rules of the seasons, the light, the weather and its effects (design
/// data `world_time.json`, spec 009).
class WorldTimeRules extends Equatable {
  /// Creates the rules from their four parts.
  const WorldTimeRules({
    required this.seasons,
    required this.light,
    required this.weather,
    required this.effects,
  });

  /// When each season starts and which countries are in the south.
  final SeasonRules seasons;

  /// The light of each season through the day.
  final LightRules light;

  /// How the weather of each day is drawn and how it dims the light.
  final WeatherRules weather;

  /// How rain, storm, snow and fog are drawn.
  final EffectRules effects;

  @override
  List<Object?> get props => [seasons, light, weather, effects];
}

/// When each season starts and which countries are in the south.
class SeasonRules extends Equatable {
  /// Creates the rules.
  const SeasonRules({required this.northStarts, required this.southCountries});

  /// The day each season starts in the north.
  final Map<Season, MonthDay> northStarts;

  /// Codes of the countries (ISO 3166, in capital letters) that are in the
  /// south when the hemisphere is automatic.
  final Set<String> southCountries;

  @override
  List<Object?> get props => [northStarts, southCountries];
}

/// A point of reference of the light: a colour and an intensity.
class LightPoint extends Equatable {
  /// Creates the point with the colour [rgb] (`0xRRGGBB`) and [intensity]
  /// (from 0 to 1).
  const LightPoint({required this.rgb, required this.intensity});

  /// Colour, as `0xRRGGBB`.
  final int rgb;

  /// Intensity, from 0 (black) to 1 (the neutral light of the render).
  final double intensity;

  @override
  List<Object?> get props => [rgb, intensity];
}

/// The light of one season.
class SeasonLight extends Equatable {
  /// Creates the light of a season.
  const SeasonLight({
    required this.sunriseMinute,
    required this.sunsetMinute,
    required this.night,
    required this.dawn,
    required this.day,
    required this.dusk,
  });

  /// Minute of the day of the sunrise: the middle of the dawn.
  final int sunriseMinute;

  /// Minute of the day of the sunset: the middle of the dusk.
  final int sunsetMinute;

  /// Light of the night.
  final LightPoint night;

  /// Light in the middle of the dawn.
  final LightPoint dawn;

  /// Light of the day.
  final LightPoint day;

  /// Light in the middle of the dusk.
  final LightPoint dusk;

  @override
  List<Object?> get props => [
    sunriseMinute,
    sunsetMinute,
    night,
    dawn,
    day,
    dusk,
  ];
}

/// The light of the world through the day.
class LightRules extends Equatable {
  /// Creates the rules.
  const LightRules({
    required this.transitionMinutes,
    required this.seasonFadeMinutes,
    required this.returnFadeSeconds,
    required this.bySeason,
  });

  /// Length of the dawn and of the dusk, in minutes of game time.
  final int transitionMinutes;

  /// Minutes of game time that the light takes to pass to the one of a new
  /// season.
  final int seasonFadeMinutes;

  /// Real seconds of the fade when the game comes back from the background.
  final double returnFadeSeconds;

  /// The light of each season.
  final Map<Season, SeasonLight> bySeason;

  @override
  List<Object?> get props => [
    transitionMinutes,
    seasonFadeMinutes,
    returnFadeSeconds,
    bySeason,
  ];
}

/// How the weather of the days of one season is drawn.
class SeasonWeather extends Equatable {
  /// Creates the weather of a season.
  const SeasonWeather({
    required this.changeProbability,
    required this.probabilities,
  });

  /// Probability that the weather of a day changes once.
  final double changeProbability;

  /// Probability of each weather in the morning. A weather that is not in
  /// the map has probability 0.
  final Map<Weather, double> probabilities;

  @override
  List<Object?> get props => [changeProbability, probabilities];
}

/// How the weather of each day is drawn and how it dims the light.
class WeatherRules extends Equatable {
  /// Creates the rules.
  const WeatherRules({
    required this.fadeMinutes,
    required this.changeFromMinute,
    required this.changeToMinute,
    required this.factors,
    required this.bySeason,
  });

  /// Minutes of game time that a change of weather takes.
  final int fadeMinutes;

  /// First minute of the day at which the weather can change.
  final int changeFromMinute;

  /// The weather changes before this minute of the day.
  final int changeToMinute;

  /// What each weather multiplies the intensity of the light by.
  final Map<Weather, double> factors;

  /// The weather of each season.
  final Map<Season, SeasonWeather> bySeason;

  @override
  List<Object?> get props => [
    fadeMinutes,
    changeFromMinute,
    changeToMinute,
    factors,
    bySeason,
  ];
}

/// Falling drops: rain, or the rain of a storm.
class RainEffect extends Equatable {
  /// Creates the effect.
  const RainEffect({
    required this.count,
    required this.speedDp,
    required this.angleDegrees,
    required this.opacity,
    required this.rgb,
  });

  /// Drops on the screen at once.
  final int count;

  /// Speed of a drop, in dp per second.
  final double speedDp;

  /// Slant of the drops from the vertical, in degrees.
  final double angleDegrees;

  /// Opacity of a drop.
  final double opacity;

  /// Colour of a drop, as `0xRRGGBB`.
  final int rgb;

  @override
  List<Object?> get props => [count, speedDp, angleDegrees, opacity, rgb];
}

/// The flashes of light of a storm.
class FlashRules extends Equatable {
  /// Creates the rules.
  const FlashRules({
    required this.minSeconds,
    required this.maxSeconds,
    required this.durationMs,
    required this.boost,
  });

  /// Shortest time between two flashes, in seconds.
  final double minSeconds;

  /// Longest time between two flashes, in seconds.
  final double maxSeconds;

  /// How long a flash lasts, in milliseconds.
  final int durationMs;

  /// How much a flash raises the intensity of the light (0.4 = +40 %).
  final double boost;

  @override
  List<Object?> get props => [minSeconds, maxSeconds, durationMs, boost];
}

/// Falling snow.
class SnowEffect extends Equatable {
  /// Creates the effect.
  const SnowEffect({
    required this.count,
    required this.speedDp,
    required this.swayDp,
    required this.opacity,
    required this.rgb,
  });

  /// Flakes on the screen at once.
  final int count;

  /// Speed of a flake, in dp per second.
  final double speedDp;

  /// How far a flake sways to each side, in dp.
  final double swayDp;

  /// Opacity of a flake.
  final double opacity;

  /// Colour of a flake, as `0xRRGGBB`.
  final int rgb;

  @override
  List<Object?> get props => [count, speedDp, swayDp, opacity, rgb];
}

/// Fog: a veil over the world with two soft bands that drift.
class FogEffect extends Equatable {
  /// Creates the effect.
  const FogEffect({
    required this.rgb,
    required this.opacity,
    required this.bandOpacity,
    required this.bandSpeedDp,
  });

  /// Colour of the veil, as `0xRRGGBB`.
  final int rgb;

  /// Opacity of the veil.
  final double opacity;

  /// Extra opacity of the bands.
  final double bandOpacity;

  /// Speed of the bands, in dp per second.
  final double bandSpeedDp;

  @override
  List<Object?> get props => [rgb, opacity, bandOpacity, bandSpeedDp];
}

/// How rain, storm, snow and fog are drawn.
class EffectRules extends Equatable {
  /// Creates the rules.
  const EffectRules({
    required this.rain,
    required this.storm,
    required this.flash,
    required this.snow,
    required this.fog,
  });

  /// Rain.
  final RainEffect rain;

  /// The rain of a storm.
  final RainEffect storm;

  /// The flashes of a storm.
  final FlashRules flash;

  /// Snow.
  final SnowEffect snow;

  /// Fog.
  final FogEffect fog;

  @override
  List<Object?> get props => [rain, storm, flash, snow, fog];
}
