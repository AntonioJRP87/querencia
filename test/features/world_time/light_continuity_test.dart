import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/data/datasources/world_time_rules_source.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/weather_timeline.dart';
import 'package:querencia/features/world_time/domain/services/world_conditions_model.dart';

import '../../support/fake_asset_bundle.dart';

/// RF-14: playing at ×1, no component of the final light changes more than
/// 1/255 between two samples 1 second apart. With the real data, for 48
/// hours from 00:00 of the day before each season starts (so the fade of
/// the season is inside) and for each pair of weathers, which change at
/// 06:00 twice, at 14:00 and in the middle of the dusk.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late WorldTimeRules rules;
  setUpAll(() async {
    final read = await WorldTimeRulesSource(
      bundle: FakeAssetBundle({
        WorldTimeRulesSource.assetPath: File(
          WorldTimeRulesSource.assetPath,
        ).readAsStringSync(),
      }),
    ).load();
    expect(read.issues, isEmpty);
    rules = read.rules;
  });

  const limit = 1 / 255;
  final pairs = [
    for (var i = 0; i < Weather.values.length; i++)
      for (var j = i + 1; j < Weather.values.length; j++)
        (Weather.values[i], Weather.values[j]),
  ];

  for (final season in Season.values) {
    test(
      '$season: 48 h, every pair of weathers',
      () {
        final model = WorldConditionsModel(rules);
        final timeline = WeatherTimeline(rules.weather);
        final start = rules.seasons.northStarts[season]!;
        final first = LocalDate(2027, start.month, start.day).previous;
        final sunset = rules.light.bySeason[season]!.sunsetMinute;

        for (final (a, b) in pairs) {
          WeatherDay day(LocalDate date, {int? change}) => WeatherDay(
            date: date,
            season: season,
            morning: change == null ? b : a,
            afternoon: change == null ? null : b,
            changeMinute: change,
          );
          final days = {
            for (final d in [
              day(first.previous),
              day(first, change: 14 * 60),
              day(first.next, change: sunset - 5),
            ])
              d.date: d,
          };

          final origin = DateTime(first.year, first.month, first.day);
          List<double>? before;
          var worst = 0.0;
          var worstAt = origin;
          for (var second = 0; second <= 48 * 3600; second++) {
            final now = origin.add(Duration(seconds: second));
            final date = timeline.weatherDateOf(now);
            final light = model
                .at(
                  now,
                  Hemisphere.north,
                  today: days[date]!,
                  previous: days[date.previous],
                )
                .light;
            final values = [
              light.r / 255 * light.intensity,
              light.g / 255 * light.intensity,
              light.b / 255 * light.intensity,
              light.intensity,
            ];
            if (before != null) {
              for (var i = 0; i < values.length; i++) {
                final change = (values[i] - before[i]).abs();
                if (change > worst) {
                  worst = change;
                  worstAt = now;
                }
              }
            }
            before = values;
          }
          expect(
            worst,
            lessThanOrEqualTo(limit),
            reason:
                '$a/$b: ${(worst * 255).toStringAsFixed(3)}/255 at $worstAt',
          );
          // Something changes: the test would pass with a light that never
          // moves.
          expect(worst, greaterThan(0));
        }
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  }
}
