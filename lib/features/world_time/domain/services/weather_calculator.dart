import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/weather_random.dart';

/// Works out the weather of a day that is not resolved yet (spec 009,
/// RF-20 to RF-23, plan 4.2).
///
/// It depends only on the seed of the game, the date and the season of the
/// weather day, and on the rules: always the same day for the same values.
class WeatherCalculator {
  /// Creates the calculator with the [rules] of the weather, already
  /// checked.
  const WeatherCalculator(this.rules);

  /// The rules of the weather.
  final WeatherRules rules;

  /// Draws used for each day: always these, in this order, so that a
  /// change of the rules of one season does not move the days of another.
  static const drawsPerDay = 4;

  /// The weather of the weather day of [date] in [season], for the game of
  /// [seed].
  WeatherDay compute({
    required int seed,
    required LocalDate date,
    required Season season,
  }) => fromDraws(date, season, drawsOf(seed: seed, date: date));

  /// The [drawsPerDay] numbers drawn for [date] in the game of [seed].
  List<double> drawsOf({required int seed, required LocalDate date}) {
    final random = WeatherRandom(seed: seed, dayNumber: date.dayNumber);
    return [for (var i = 0; i < drawsPerDay; i++) random.nextDouble()];
  }

  /// The weather day given by [draws] (from 0 to 1): the weather of the
  /// morning, whether it changes, the weather of the afternoon and the
  /// minute of the change.
  WeatherDay fromDraws(LocalDate date, Season season, List<double> draws) {
    final [morningDraw, changeDraw, afternoonDraw, minuteDraw] = draws;
    final weather = rules.bySeason[season]!;
    final probabilities = weather.probabilities;
    final morning = _pick(probabilities, morningDraw);

    if (changeDraw < weather.changeProbability) {
      final rest = {
        for (final MapEntry(key: kind, value: p) in probabilities.entries)
          if (kind != morning && p > 0) kind: p,
      };
      if (rest.isNotEmpty) {
        final total = rest.values.fold<double>(0, (a, b) => a + b);
        final afternoon = _pick({
          for (final MapEntry(key: kind, value: p) in rest.entries)
            kind: p / total,
        }, afternoonDraw);
        final from = rules.changeFromMinute;
        final span = rules.changeToMinute - from;
        return WeatherDay(
          date: date,
          season: season,
          morning: morning,
          afternoon: afternoon,
          changeMinute: from + (minuteDraw * span).floor(),
        );
      }
    }
    return WeatherDay(date: date, season: season, morning: morning);
  }

  /// The first weather, in the order of [Weather], at which the
  /// probabilities added up pass [draw]; if rounding leaves the sum below
  /// [draw], the last weather that can happen. If no weather can happen
  /// (rules that were not checked), sunny, as the default weather (RF-43).
  Weather _pick(Map<Weather, double> probabilities, double draw) {
    var sum = 0.0;
    var last = Weather.sunny;
    for (final kind in Weather.values) {
      final p = probabilities[kind] ?? 0;
      if (p <= 0) continue;
      sum += p;
      last = kind;
      if (draw < sum) return kind;
    }
    return last;
  }
}
