import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/light_sample.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// The phase and the light of each minute of the day, by season (spec 009,
/// RF-10 and RF-13).
///
/// The dawn and the dusk last `transitionMinutes` and are centred on the
/// hours of sunrise and sunset, where the light is the one of their middle.
/// The light goes in straight lines from the night to the middle of the dawn
/// and from there to the day, and from the day to the middle of the dusk and
/// from there to the night.
class DayLight {
  /// Creates the light with [rules], already checked: each transition fits
  /// in the day without crossing midnight or the other one.
  const DayLight(this.rules);

  /// The rules of the light.
  final LightRules rules;

  double get _half => rules.transitionMinutes / 2;

  /// The phase of the light at [minuteOfDay] (from 0 to 1440, with
  /// fraction) in [season].
  LightPhase phaseAt(double minuteOfDay, Season season) {
    final light = rules.bySeason[season]!;
    final m = minuteOfDay;
    if (m < light.sunriseMinute - _half) return LightPhase.night;
    if (m < light.sunriseMinute + _half) return LightPhase.dawn;
    if (m < light.sunsetMinute - _half) return LightPhase.day;
    if (m < light.sunsetMinute + _half) return LightPhase.dusk;
    return LightPhase.night;
  }

  /// The light at [minuteOfDay] (from 0 to 1440, with fraction) in [season],
  /// before the weather.
  LightSample sampleAt(double minuteOfDay, Season season) {
    final light = rules.bySeason[season]!;
    final h = _half;
    final m = minuteOfDay;
    final sunrise = light.sunriseMinute;
    final sunset = light.sunsetMinute;
    final night = LightSample.of(light.night);
    final day = LightSample.of(light.day);
    final dawn = LightSample.of(light.dawn);
    final dusk = LightSample.of(light.dusk);

    switch (phaseAt(m, season)) {
      case LightPhase.night:
        return night;
      case LightPhase.day:
        return day;
      case LightPhase.dawn:
        return m < sunrise
            ? LightSample.lerp(night, dawn, (m - (sunrise - h)) / h)
            : LightSample.lerp(dawn, day, (m - sunrise) / h);
      case LightPhase.dusk:
        return m < sunset
            ? LightSample.lerp(day, dusk, (m - (sunset - h)) / h)
            : LightSample.lerp(dusk, night, (m - sunset) / h);
    }
  }
}
