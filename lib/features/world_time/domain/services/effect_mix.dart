import 'package:equatable/equatable.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_blend.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// How much of each effect is drawn at a moment.
class EffectLevels extends Equatable {
  /// Creates the levels.
  const EffectLevels({
    required this.rain,
    required this.storm,
    required this.snow,
    required this.fog,
    required this.flashes,
  });

  /// The drops of rain.
  final RainEffect rain;

  /// The drops of the storm.
  final RainEffect storm;

  /// The snow.
  final SnowEffect snow;

  /// The veil of fog.
  final FogEffect fog;

  /// How much of the storm there is, from 0 to 1: the flashes are drawn
  /// only while it is above 0.
  final double flashes;

  /// Whether nothing is drawn (sunny or cloudy, RF-34).
  bool get isEmpty =>
      rain.count == 0 &&
      storm.count == 0 &&
      snow.count == 0 &&
      fog.opacity == 0 &&
      fog.bandOpacity == 0 &&
      flashes == 0;

  @override
  List<Object?> get props => [rain, storm, snow, fog, flashes];
}

/// The effects of the weather seen (spec 009, RF-16, RF-30 to RF-35).
///
/// Each effect is the one of the data times its share of the blend: the
/// weather that leaves × (1 − progress) and the one that comes × progress.
/// The share scales how many drops or flakes there are and their opacity
/// (and the opacity of the fog); the speed, the slant, the sway and the
/// colour stay those of the data, so the drops do not slow down as they
/// fade.
class EffectMix {
  /// Creates the mix with the [rules] of the effects.
  const EffectMix(this.rules);

  /// The rules of the effects.
  final EffectRules rules;

  /// The levels for [blend].
  EffectLevels at(WeatherBlend blend) {
    double share(Weather weather) =>
        (blend.from == weather ? 1 - blend.progress : 0) +
        (blend.to == weather ? blend.progress : 0);

    final storm = share(Weather.storm);
    return EffectLevels(
      rain: _drops(rules.rain, share(Weather.rain)),
      storm: _drops(rules.storm, storm),
      snow: _snow(rules.snow, share(Weather.snow)),
      fog: _fog(rules.fog, share(Weather.fog)),
      flashes: storm,
    );
  }

  RainEffect _drops(RainEffect effect, double share) => RainEffect(
    count: (effect.count * share).round(),
    speedDp: effect.speedDp,
    angleDegrees: effect.angleDegrees,
    opacity: effect.opacity * share,
    rgb: effect.rgb,
  );

  SnowEffect _snow(SnowEffect effect, double share) => SnowEffect(
    count: (effect.count * share).round(),
    speedDp: effect.speedDp,
    swayDp: effect.swayDp,
    opacity: effect.opacity * share,
    rgb: effect.rgb,
  );

  FogEffect _fog(FogEffect effect, double share) => FogEffect(
    rgb: effect.rgb,
    opacity: effect.opacity * share,
    bandOpacity: effect.bandOpacity * share,
    bandSpeedDp: effect.bandSpeedDp,
  );
}
