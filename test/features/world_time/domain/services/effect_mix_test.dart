import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/data/datasources/world_time_rules_source.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_blend.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/effect_mix.dart';

import '../../../../support/fake_asset_bundle.dart';

/// Within 1 % of [value] (RF-35).
Matcher _near(num value) => closeTo(value, value.abs() * 0.01 + 1e-9);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late EffectRules rules;
  late EffectMix mix;
  setUpAll(() async {
    final read = await WorldTimeRulesSource(
      bundle: FakeAssetBundle({
        WorldTimeRulesSource.assetPath: File(
          WorldTimeRulesSource.assetPath,
        ).readAsStringSync(),
      }),
    ).load();
    expect(read.issues, isEmpty);
    rules = read.rules.effects;
    mix = EffectMix(rules);
  });

  EffectLevels still(Weather weather) => mix.at(WeatherBlend.still(weather));

  group('with one weather, the values of the data (RF-35, ±1 %)', () {
    test('rain (RF-30)', () {
      final rain = still(Weather.rain).rain;
      expect(rain.count, _near(120));
      expect(rain.speedDp, _near(900));
      expect(rain.angleDegrees, _near(12));
      expect(rain.opacity, _near(0.45));
      expect(rain.rgb, 0xBFD0DC);
      expect(still(Weather.rain).storm.count, 0);
    });

    test('storm: denser and faster rain, with flashes (RF-31)', () {
      final levels = still(Weather.storm);
      expect(levels.storm.count, _near(260));
      expect(levels.storm.speedDp, _near(1300));
      expect(levels.storm.angleDegrees, _near(20));
      expect(levels.storm.opacity, _near(0.55));
      expect(levels.storm.count, greaterThan(rules.rain.count));
      expect(levels.storm.speedDp, greaterThan(rules.rain.speedDp));
      expect(levels.flashes, 1);
      expect(levels.rain.count, 0);
    });

    test('snow (RF-32)', () {
      final snow = still(Weather.snow).snow;
      expect(snow.count, _near(90));
      expect(snow.speedDp, _near(60));
      expect(snow.swayDp, _near(20));
      expect(snow.opacity, _near(0.85));
      expect(snow.rgb, 0xF4F6F8);
    });

    test('fog (RF-33)', () {
      final fog = still(Weather.fog).fog;
      expect(fog.rgb, 0xDCE3E8);
      expect(fog.opacity, _near(0.35));
      expect(fog.bandOpacity, _near(0.10));
      expect(fog.bandSpeedDp, _near(6));
    });

    test('sunny and cloudy show no effect (RF-34)', () {
      for (final weather in [Weather.sunny, Weather.cloudy]) {
        final levels = still(weather);
        expect(levels.isEmpty, isTrue, reason: '$weather');
        expect(levels.rain.count, 0);
        expect(levels.storm.count, 0);
        expect(levels.snow.count, 0);
        expect(levels.fog.opacity, 0);
        expect(levels.flashes, 0);
      }
      expect(still(Weather.rain).isEmpty, isFalse);
    });
  });

  group('during a change of weather (RF-16)', () {
    test('the weather that leaves goes down and the one that comes goes '
        'up', () {
      final levels = mix.at(
        const WeatherBlend(Weather.rain, Weather.snow, 0.25),
      );
      expect(levels.rain.count, 90);
      expect(levels.rain.opacity, _near(0.45 * 0.75));
      expect(levels.snow.count, 23);
      expect(levels.snow.opacity, _near(0.85 * 0.25));
    });

    test('the speed, the slant and the colour do not change', () {
      final levels = mix.at(
        const WeatherBlend(Weather.storm, Weather.sunny, 0.5),
      );
      expect(levels.storm.count, 130);
      expect(levels.storm.speedDp, 1300);
      expect(levels.storm.angleDegrees, 20);
      expect(levels.storm.rgb, 0xBFD0DC);
      expect(levels.flashes, 0.5);
    });

    test('at the start it is all the weather before, at the end all the '
        'new one', () {
      expect(
        mix.at(const WeatherBlend(Weather.fog, Weather.rain, 0)),
        still(Weather.fog),
      );
      expect(
        mix.at(const WeatherBlend(Weather.fog, Weather.rain, 1)),
        still(Weather.rain),
      );
    });
  });
}
