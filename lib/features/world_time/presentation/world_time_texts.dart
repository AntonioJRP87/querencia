import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';

/// The names of the seasons, the weathers, the phases of the light and the
/// hemispheres in the language of the app (spec 009, RF-49).
///
/// Each one is an exhaustive `switch`: a new value of an enum does not
/// compile until it has its text.
class WorldTimeTexts {
  /// Creates the texts with those of the app.
  const WorldTimeTexts(this._texts);

  final AppLocalizations _texts;

  /// The name of [season].
  String season(Season season) => switch (season) {
    Season.spring => _texts.seasonSpring,
    Season.summer => _texts.seasonSummer,
    Season.autumn => _texts.seasonAutumn,
    Season.winter => _texts.seasonWinter,
  };

  /// The name of [weather].
  String weather(Weather weather) => switch (weather) {
    Weather.sunny => _texts.weatherSunny,
    Weather.cloudy => _texts.weatherCloudy,
    Weather.rain => _texts.weatherRain,
    Weather.storm => _texts.weatherStorm,
    Weather.snow => _texts.weatherSnow,
    Weather.fog => _texts.weatherFog,
  };

  /// The name of the phase of the light.
  String phase(LightPhase phase) => switch (phase) {
    LightPhase.night => _texts.lightNight,
    LightPhase.dawn => _texts.lightDawn,
    LightPhase.day => _texts.lightDay,
    LightPhase.dusk => _texts.lightDusk,
  };

  /// The name of [hemisphere].
  String hemisphere(Hemisphere hemisphere) => switch (hemisphere) {
    Hemisphere.north => _texts.hemisphereNorth,
    Hemisphere.south => _texts.hemisphereSouth,
  };

  /// The name of the preference of hemisphere.
  String preference(HemispherePreference preference) => switch (preference) {
    HemispherePreference.automatic => _texts.hemisphereAutomatic,
    HemispherePreference.north => _texts.hemisphereNorth,
    HemispherePreference.south => _texts.hemisphereSouth,
  };
}
