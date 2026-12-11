import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/weather_calculator.dart';

const _date = LocalDate(2027, 4, 2);

/// Spring of the GDD; the other seasons are given in each test.
const _spring = SeasonWeather(
  changeProbability: 0.3,
  probabilities: {
    Weather.sunny: 0.4,
    Weather.cloudy: 0.25,
    Weather.rain: 0.2,
    Weather.storm: 0.05,
    Weather.snow: 0,
    Weather.fog: 0.1,
  },
);

WeatherRules _rules(Map<Season, SeasonWeather> bySeason) => WeatherRules(
  fadeMinutes: 10,
  changeFromMinute: 600,
  changeToMinute: 1200,
  factors: {for (final weather in Weather.values) weather: 1},
  bySeason: bySeason,
);

final WeatherCalculator _calculator = WeatherCalculator(
  _rules({for (final season in Season.values) season: _spring}),
);

WeatherDay _fromDraws(List<double> draws, [WeatherCalculator? calculator]) =>
    (calculator ?? _calculator).fromDraws(_date, Season.spring, draws);

void main() {
  group('the weather of the morning (RF-20)', () {
    test('adds up the probabilities in the order of the weathers', () {
      expect(_fromDraws([0, 0.9, 0, 0]).morning, Weather.sunny);
      expect(_fromDraws([0.39, 0.9, 0, 0]).morning, Weather.sunny);
      expect(_fromDraws([0.4, 0.9, 0, 0]).morning, Weather.cloudy);
      expect(_fromDraws([0.64, 0.9, 0, 0]).morning, Weather.cloudy);
      expect(_fromDraws([0.66, 0.9, 0, 0]).morning, Weather.rain);
      expect(_fromDraws([0.87, 0.9, 0, 0]).morning, Weather.storm);
      // Snow has 0: from 0.9 it is fog (0.91, away from the rounding of
      // the sum).
      expect(_fromDraws([0.91, 0.9, 0, 0]).morning, Weather.fog);
      expect(_fromDraws([0.9999, 0.9, 0, 0]).morning, Weather.fog);
    });

    test('if the sum stays a little below 1, a draw above it gives the '
        'last weather that can happen', () {
      final calculator = WeatherCalculator(
        _rules({
          for (final season in Season.values)
            season: const SeasonWeather(
              changeProbability: 0,
              probabilities: {
                Weather.sunny: 0.5,
                Weather.cloudy: 0.4995,
                Weather.rain: 0,
                Weather.storm: 0,
                Weather.snow: 0,
                Weather.fog: 0,
              },
            ),
        }),
      );
      expect(_fromDraws([0.9998, 0, 0, 0], calculator).morning, Weather.cloudy);
    });

    test('if no weather can happen (rules not checked), it is sunny and does '
        'not throw', () {
      final calculator = WeatherCalculator(
        _rules({
          for (final season in Season.values)
            season: const SeasonWeather(
              changeProbability: 1,
              probabilities: {Weather.rain: 0},
            ),
        }),
      );
      final day = _fromDraws([0.5, 0, 0.5, 0.5], calculator);
      expect(day.morning, Weather.sunny);
      expect(day.hasChange, isFalse);
    });
  });

  group('the change of the afternoon (RF-21)', () {
    test('there is a change only if the second draw is below the '
        'probability of change', () {
      expect(_fromDraws([0, 0.29, 0, 0]).hasChange, isTrue);
      expect(_fromDraws([0, 0.3, 0, 0]).hasChange, isFalse);
      final day = _fromDraws([0, 0.9, 0.5, 0.5]);
      expect(day.afternoon, isNull);
      expect(day.changeMinute, isNull);
    });

    test('the afternoon is drawn among the other weathers, with their '
        'probabilities made to add up to 1', () {
      // Without sunny (0.4): cloudy 0.25, rain 0.2, storm 0.05 and fog 0.1
      // over 0.6 are 0.4167, 0.3333, 0.0833 and 0.1667; added up 0.4167,
      // 0.75, 0.8333 and 1.
      expect(_fromDraws([0, 0, 0.41, 0]).afternoon, Weather.cloudy);
      expect(_fromDraws([0, 0, 0.42, 0]).afternoon, Weather.rain);
      expect(_fromDraws([0, 0, 0.74, 0]).afternoon, Weather.rain);
      expect(_fromDraws([0, 0, 0.76, 0]).afternoon, Weather.storm);
      expect(_fromDraws([0, 0, 0.84, 0]).afternoon, Weather.fog);
      expect(_fromDraws([0, 0, 0.9999, 0]).afternoon, Weather.fog);
    });

    test('the afternoon is never the weather of the morning', () {
      for (var u3 = 0.0; u3 < 1; u3 += 0.01) {
        expect(_fromDraws([0.5, 0, u3, 0]).afternoon, isNot(Weather.cloudy));
      }
    });

    test('the minute of the change is in [10:00, 20:00)', () {
      expect(_fromDraws([0, 0, 0, 0]).changeMinute, 600);
      expect(_fromDraws([0, 0, 0, 0.5]).changeMinute, 900);
      expect(_fromDraws([0, 0, 0, 0.99999]).changeMinute, 1199);
    });

    test('a season with only one weather never changes', () {
      final calculator = WeatherCalculator(
        _rules({
          for (final season in Season.values)
            season: const SeasonWeather(
              changeProbability: 1,
              probabilities: {Weather.sunny: 1, Weather.rain: 0},
            ),
        }),
      );
      final day = _fromDraws([0.5, 0, 0.5, 0.5], calculator);
      expect(day.morning, Weather.sunny);
      expect(day.hasChange, isFalse);
    });
  });

  group('compute (RF-23)', () {
    test('gives the date and the season asked for', () {
      final day = _calculator.compute(
        seed: 1,
        date: _date,
        season: Season.autumn,
      );
      expect(day.date, _date);
      expect(day.season, Season.autumn);
    });

    test('the same seed, date and season give the same day', () {
      for (var i = 0; i < 50; i++) {
        final date = LocalDate.fromDayNumber(_date.dayNumber + i);
        expect(
          _calculator.compute(seed: 99, date: date, season: Season.spring),
          _calculator.compute(seed: 99, date: date, season: Season.spring),
        );
      }
    });

    test('uses always 4 draws, in order, from the generator of the seed '
        'and the day', () {
      final days = [
        for (var i = 0; i < 200; i++)
          LocalDate.fromDayNumber(_date.dayNumber + i),
      ];
      for (final date in days) {
        final draws = _calculator.drawsOf(seed: 7, date: date);
        expect(draws, hasLength(4));
        expect(
          _calculator.compute(seed: 7, date: date, season: Season.spring),
          _calculator.fromDraws(date, Season.spring, draws),
        );
      }
    });

    test('the minute of the change of 2000 days is always in [600, '
        '1200)', () {
      final calculator = WeatherCalculator(
        _rules({
          for (final season in Season.values)
            season: const SeasonWeather(
              changeProbability: 1,
              probabilities: {Weather.sunny: 0.5, Weather.fog: 0.5},
            ),
        }),
      );
      for (var i = 0; i < 2000; i++) {
        final day = calculator.compute(
          seed: 3,
          date: LocalDate.fromDayNumber(i),
          season: Season.summer,
        );
        expect(day.changeMinute, inInclusiveRange(600, 1199));
      }
    });
  });
}
