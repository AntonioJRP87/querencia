import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/light_sample.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_blend.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/day_light.dart';
import 'package:querencia/features/world_time/domain/services/world_conditions_model.dart';

/// A light in which each season has its own night, so that the fade of
/// the season shows.
SeasonLight _seasonLight(int night) => SeasonLight(
  sunriseMinute: 7 * 60 + 30,
  sunsetMinute: 20 * 60 + 30,
  night: LightPoint(rgb: night, intensity: 0.5),
  dawn: const LightPoint(rgb: 0xFFC080, intensity: 0.9),
  day: const LightPoint(rgb: 0xFFFFFF, intensity: 1),
  dusk: const LightPoint(rgb: 0xFF8060, intensity: 0.8),
);

const Map<Weather, double> _factors = {
  Weather.sunny: 1.0,
  Weather.cloudy: 0.85,
  Weather.rain: 0.75,
  Weather.storm: 0.65,
  Weather.snow: 0.9,
  Weather.fog: 0.85,
};

final WorldTimeRules _rules = WorldTimeRules(
  seasons: WorldTimeDefaults.seasons,
  light: LightRules(
    transitionMinutes: 60,
    seasonFadeMinutes: 10,
    returnFadeSeconds: 1,
    bySeason: {
      Season.spring: _seasonLight(0x406080),
      Season.summer: _seasonLight(0x6080A0),
      Season.autumn: _seasonLight(0x504070),
      Season.winter: _seasonLight(0x203040),
    },
  ),
  weather: WeatherRules(
    fadeMinutes: 10,
    changeFromMinute: 600,
    changeToMinute: 1200,
    factors: _factors,
    bySeason: WorldTimeDefaults.weather.bySeason,
  ),
  effects: WorldTimeDefaults.effects,
);

final WorldConditionsModel _model = WorldConditionsModel(_rules);
final DayLight _light = DayLight(_rules.light);

WeatherDay _still(LocalDate date, Weather weather) =>
    WeatherDay(date: date, season: Season.spring, morning: weather);

/// Light of [season] at [minute] with the weather [factor], worked out here
/// on its own.
LightSample _expected(double minute, Season season, double factor) =>
    _light.sampleAt(minute, season).scaled(factor);

void main() {
  // 20 March 2027: the first day of spring in the north.
  const firstOfSpring = LocalDate(2027, 3, 20);
  final sunnyDays = (
    today: _still(firstOfSpring.previous, Weather.sunny),
    previous: _still(firstOfSpring.previous.previous, Weather.sunny),
  );

  group('season and light', () {
    test('gives the date, season, phase, hemisphere and weather day', () {
      final day = _still(const LocalDate(2027, 7, 1), Weather.sunny);
      final conditions = _model.at(
        DateTime(2027, 7, 1, 13),
        Hemisphere.north,
        today: day,
        previous: null,
      );
      expect(conditions.date, const LocalDate(2027, 7, 1));
      expect(conditions.season, Season.summer);
      expect(conditions.hemisphere, Hemisphere.north);
      expect(conditions.phase, LightPhase.day);
      expect(conditions.weatherDate, const LocalDate(2027, 7, 1));
      expect(conditions.weather, Weather.sunny);
      expect(conditions.light, _expected(13 * 60, Season.summer, 1));
    });

    test('the same day in the south is the opposite season (RF-8)', () {
      final day = _still(const LocalDate(2027, 7, 1), Weather.sunny);
      final conditions = _model.at(
        DateTime(2027, 7, 1, 2),
        Hemisphere.south,
        today: day,
        previous: null,
      );
      expect(conditions.season, Season.winter);
      expect(conditions.light, _expected(2 * 60, Season.winter, 1));
    });

    test('at 00:00 of a new season the light fades from the old one in 10 '
        'minutes (RF-3, RF-17)', () {
      LightSample at(int minute, [int second = 0]) => _model
          .at(
            DateTime(2027, 3, 20, 0, minute, second),
            Hemisphere.north,
            today: sunnyDays.today,
            previous: sunnyDays.previous,
          )
          .light;

      final winter = _expected(0, Season.winter, 1);
      final spring = _expected(0, Season.spring, 1);
      expect(
        _model
            .at(
              DateTime(2027, 3, 19, 23, 59, 59),
              Hemisphere.north,
              today: sunnyDays.previous,
              previous: null,
            )
            .season,
        Season.winter,
      );
      expect(at(0), winter);
      expect(at(5), LightSample.lerp(winter, spring, 0.5));
      expect(at(10), spring);
      expect(at(30), spring);
    });
  });

  group('the weather dims the light (RF-15, RF-16)', () {
    const date = LocalDate(2027, 5, 10);

    test('by its factor, by day and by night, without changing the '
        'colour', () {
      final rain = _still(date, Weather.rain);
      for (final hour in [13, 23]) {
        final light = _model
            .at(
              DateTime(2027, 5, 10, hour),
              Hemisphere.north,
              today: rain,
              previous: null,
            )
            .light;
        final clear = _light.sampleAt(hour * 60.0, Season.spring);
        expect(light.intensity, closeTo(clear.intensity * 0.75, 1e-12));
        expect([light.r, light.g, light.b], [clear.r, clear.g, clear.b]);
      }
    });

    test('during a change the factor goes from one weather to the other', () {
      final day = WeatherDay(
        date: date,
        season: Season.spring,
        morning: Weather.sunny,
        afternoon: Weather.storm,
        changeMinute: 12 * 60,
      );
      final conditions = _model.at(
        DateTime(2027, 5, 10, 12, 5),
        Hemisphere.north,
        today: day,
        previous: null,
      );
      expect(
        conditions.blend,
        const WeatherBlend(Weather.sunny, Weather.storm, 0.5),
      );
      expect(conditions.weather, Weather.storm);
      expect(
        conditions.light.intensity,
        closeTo(1 * (1 + (0.65 - 1) * 0.5), 1e-12),
      );
    });

    test('a dusk and a change of weather at once are multiplied (RF-18)', () {
      // Sunset at 20:30; the weather changes at 20:20, from fog to rain.
      final day = WeatherDay(
        date: date,
        season: Season.spring,
        morning: Weather.fog,
        afternoon: Weather.rain,
        changeMinute: 20 * 60 + 20,
      );
      const minute = 20 * 60 + 24.0;
      final conditions = _model.at(
        DateTime(2027, 5, 10, 20, 24),
        Hemisphere.north,
        today: day,
        previous: null,
      );
      expect(conditions.phase, LightPhase.dusk);
      const factor = 0.85 + (0.75 - 0.85) * 0.4;
      final expected = _expected(minute, Season.spring, factor);
      expect(conditions.light.r, closeTo(expected.r, 1e-9));
      expect(conditions.light.intensity, closeTo(expected.intensity, 1e-12));
    });

    test('a fade of season and one of weather at once are multiplied '
        '(RF-18)', () {
      // At 00:05 of the first day of spring, while the weather of the day
      // before changes from sunny to snow at 23:58 + 10 min (not possible
      // with the data, but the model must not care).
      final today = WeatherDay(
        date: firstOfSpring.previous,
        season: Season.winter,
        morning: Weather.sunny,
        afternoon: Weather.snow,
        changeMinute: 1438,
      );
      final conditions = _model.at(
        DateTime(2027, 3, 20, 0, 5),
        Hemisphere.north,
        today: today,
        previous: null,
      );
      // 7 minutes of 10 into the fade of the weather.
      const factor = 1 + (0.9 - 1) * 0.7;
      final light = LightSample.lerp(
        _expected(5, Season.winter, 1),
        _expected(5, Season.spring, 1),
        0.5,
      ).scaled(factor);
      expect(conditions.light.intensity, closeTo(light.intensity, 1e-12));
      expect(conditions.light.g, closeTo(light.g, 1e-9));
    });
  });

  group('the forcing of dev (RF-47)', () {
    const date = LocalDate(2027, 5, 10);

    test('a forced weather is shown at once, without fade', () {
      final conditions = _model.at(
        DateTime(2027, 5, 10, 13),
        Hemisphere.north,
        today: _still(date, Weather.sunny),
        previous: null,
        overrides: const WorldOverrides(weather: Weather.storm),
      );
      expect(conditions.blend, const WeatherBlend.still(Weather.storm));
      expect(conditions.light, _expected(13 * 60, Season.spring, 0.65));
      // The weather day is still the real one.
      expect(conditions.weatherDate, date);
    });

    test('a forced season gives its light, without the fade of 00:00', () {
      final conditions = _model.at(
        DateTime(2027, 3, 20, 0, 5),
        Hemisphere.north,
        today: sunnyDays.today,
        previous: sunnyDays.previous,
        overrides: const WorldOverrides(season: Season.autumn),
      );
      expect(conditions.season, Season.autumn);
      expect(conditions.light, _expected(5, Season.autumn, 1));
    });

    test('without forcing, nothing is forced', () {
      expect(WorldOverrides.none.weather, isNull);
      expect(WorldOverrides.none.season, isNull);
    });
  });
}
