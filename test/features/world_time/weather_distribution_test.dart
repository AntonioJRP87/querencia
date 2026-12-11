import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/data/datasources/world_time_rules_source.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/weather_calculator.dart';

import '../../support/fake_asset_bundle.dart';

/// RNF-4 (QUER-176): in 10,000 days of each season, with a fixed seed and
/// the real data, each frequency is within 2 points of what is expected.
const _days = 10000;
const _seed = 20271211;
const _tolerance = 0.02;

/// The expected share of each weather in the afternoon of the days with a
/// change: the morning is drawn first, and the afternoon among the others.
Map<Weather, double> _expectedAfternoon(Map<Weather, double> p) => {
  for (final afternoon in Weather.values)
    afternoon: [
      for (final morning in Weather.values)
        if (morning != afternoon && (p[morning] ?? 0) < 1)
          (p[morning] ?? 0) * (p[afternoon] ?? 0) / (1 - (p[morning] ?? 0)),
    ].fold(0, (a, b) => a + b),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late WeatherRules rules;
  setUpAll(() async {
    final read = await WorldTimeRulesSource(
      bundle: FakeAssetBundle({
        WorldTimeRulesSource.assetPath: File(
          WorldTimeRulesSource.assetPath,
        ).readAsStringSync(),
      }),
    ).load();
    expect(read.issues, isEmpty);
    rules = read.rules.weather;
  });

  for (final season in Season.values) {
    group('$season', () {
      late List<WeatherDay> days;
      late List<WeatherDay> changed;
      late SeasonWeather expected;

      setUpAll(() {
        final calculator = WeatherCalculator(rules);
        days = [
          for (var i = 0; i < _days; i++)
            calculator.compute(
              seed: _seed,
              date: LocalDate.fromDayNumber(i),
              season: season,
            ),
        ];
        changed = days.where((day) => day.hasChange).toList();
        expected = rules.bySeason[season]!;
      });

      double share(Iterable<WeatherDay> of, bool Function(WeatherDay) test) =>
          of.where(test).length / of.length;

      test('the weather of the morning', () {
        for (final weather in Weather.values) {
          expect(
            share(days, (day) => day.morning == weather),
            closeTo(expected.probabilities[weather] ?? 0, _tolerance),
            reason: '$weather',
          );
        }
      });

      test('the days with a change', () {
        expect(
          changed.length / days.length,
          closeTo(expected.changeProbability, _tolerance),
        );
      });

      test('the weather of the afternoon, over the days with a change', () {
        final afternoon = _expectedAfternoon(expected.probabilities);
        expect(
          afternoon.values.fold<double>(0, (a, b) => a + b),
          closeTo(1, 1e-9),
        );
        for (final weather in Weather.values) {
          expect(
            share(changed, (day) => day.afternoon == weather),
            closeTo(afternoon[weather]!, _tolerance),
            reason: '$weather',
          );
        }
      });

      test('the hour of the change, in bands of 1 hour', () {
        final from = rules.changeFromMinute;
        final bands = (rules.changeToMinute - from) ~/ 60;
        for (var band = 0; band < bands; band++) {
          expect(
            share(
              changed,
              (day) => (day.changeMinute! - from) ~/ 60 == band,
            ),
            closeTo(1 / bands, _tolerance),
            reason: 'band $band',
          );
        }
      });
    });
  }
}
