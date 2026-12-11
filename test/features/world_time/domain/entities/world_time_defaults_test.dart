import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// The values used when `world_time.json` is wrong (RF-43). They are fixed
/// in the code: an exception to the rule that game rules live in the data,
/// approved for spec 009.
void main() {
  group('seasons by default', () {
    test('are the dates of the north of the GDD, with no country in the '
        'south', () {
      const seasons = WorldTimeDefaults.seasons;
      expect(seasons.northStarts, {
        Season.spring: const MonthDay(3, 20),
        Season.summer: const MonthDay(6, 21),
        Season.autumn: const MonthDay(9, 23),
        Season.winter: const MonthDay(12, 21),
      });
      expect(seasons.southCountries, isEmpty);
    });
  });

  group('light by default', () {
    test('is neutral: white at intensity 1 at every hour of every '
        'season', () {
      const light = WorldTimeDefaults.light;
      expect(light.bySeason.keys.toSet(), Season.values.toSet());
      for (final season in light.bySeason.values) {
        for (final point in [
          season.night,
          season.dawn,
          season.day,
          season.dusk,
        ]) {
          expect(point, const LightPoint(rgb: 0xFFFFFF, intensity: 1));
        }
      }
    });

    test('has no fades', () {
      expect(WorldTimeDefaults.light.seasonFadeMinutes, 0);
      expect(WorldTimeDefaults.light.returnFadeSeconds, 0);
    });
  });

  group('weather by default', () {
    test('is always sunny and never changes', () {
      const weather = WorldTimeDefaults.weather;
      expect(weather.bySeason.keys.toSet(), Season.values.toSet());
      for (final season in weather.bySeason.values) {
        expect(season.probabilities, {Weather.sunny: 1.0});
        expect(season.changeProbability, 0);
      }
    });

    test('does not dim the light', () {
      for (final weather in Weather.values) {
        expect(
          WorldTimeDefaults.weather.factors[weather],
          1,
          reason: '$weather',
        );
      }
    });

    test('keeps the window of the change inside the day', () {
      const weather = WorldTimeDefaults.weather;
      expect(weather.changeFromMinute, 600);
      expect(weather.changeToMinute, 1200);
    });
  });

  group('effects by default', () {
    test('draw nothing', () {
      const effects = WorldTimeDefaults.effects;
      expect(effects.rain.count, 0);
      expect(effects.storm.count, 0);
      expect(effects.snow.count, 0);
      expect(effects.fog.opacity, 0);
      expect(effects.fog.bandOpacity, 0);
      expect(effects.flash.boost, 0);
    });
  });

  test('all the rules by default are the four parts together', () {
    expect(
      WorldTimeDefaults.rules,
      const WorldTimeRules(
        seasons: WorldTimeDefaults.seasons,
        light: WorldTimeDefaults.light,
        weather: WorldTimeDefaults.weather,
        effects: WorldTimeDefaults.effects,
      ),
    );
  });
}
