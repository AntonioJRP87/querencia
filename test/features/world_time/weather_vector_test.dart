import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/data/datasources/world_time_rules_source.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/services/season_calendar.dart';
import 'package:querencia/features/world_time/domain/services/weather_calculator.dart';

import '../../support/fake_asset_bundle.dart';

/// RNF-3 (QUER-174): the weather of 365 days in a row, with the seed 12345,
/// in the north and with the real data, must be exactly the one of the
/// reference file. That file was made by an implementation of the plan
/// (4.1 and 4.2) apart from the game, not by this code. If the data or the
/// generator change, this test fails on purpose: the days already played
/// would get another weather.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('365 days with the seed 12345 give the weather of the reference '
      'file', () async {
    final read = await WorldTimeRulesSource(
      bundle: FakeAssetBundle({
        WorldTimeRulesSource.assetPath: File(
          WorldTimeRulesSource.assetPath,
        ).readAsStringSync(),
      }),
    ).load();
    expect(read.issues, isEmpty);
    final rules = read.rules;
    final calendar = SeasonCalendar(rules.seasons.northStarts);
    final calculator = WeatherCalculator(rules.weather);

    final reference =
        jsonDecode(
              File(
                'test/fixtures/world_time/weather_vector.json',
              ).readAsStringSync(),
            )
            as Map<String, Object?>;
    expect(reference['hemisphere'], 'north');
    final seed = reference['seed']! as int;
    final days = (reference['days']! as List<Object?>)
        .cast<Map<String, Object?>>();
    expect(days, hasLength(365));

    for (final expected in days) {
      final parts = (expected['date']! as String).split('-').map(int.parse);
      final date = LocalDate(parts.first, parts.elementAt(1), parts.last);
      final season = calendar.seasonOf(date, Hemisphere.north);
      expect(season, Season.values.byName(expected['season']! as String));

      final afternoon = expected['afternoon'] as String?;
      expect(
        calculator.compute(seed: seed, date: date, season: season),
        WeatherDay(
          date: date,
          season: season,
          morning: Weather.values.byName(expected['morning']! as String),
          afternoon: afternoon == null
              ? null
              : Weather.values.byName(afternoon),
          changeMinute: expected['changeMinute'] as int?,
        ),
        reason: '$date',
      );
    }
  });
}
