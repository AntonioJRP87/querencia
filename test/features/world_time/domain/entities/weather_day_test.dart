import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';

const _date = LocalDate(2027, 4, 2);

WeatherDay _day(Weather morning, [Weather? afternoon]) => WeatherDay(
  date: _date,
  season: Season.spring,
  morning: morning,
  afternoon: afternoon,
  changeMinute: afternoon == null ? null : 14 * 60,
);

void main() {
  group('WeatherDay', () {
    test('without a change, it is the weather of the morning all day', () {
      final day = _day(Weather.cloudy);
      expect(day.hasChange, isFalse);
      expect(day.finalWeather, Weather.cloudy);
      for (final minute in [360.0, 840.0, 1439.0, 1800.0]) {
        expect(day.weatherAtMinute(minute), Weather.cloudy);
      }
    });

    test('with a change, the afternoon starts at the minute of the '
        'change', () {
      final day = _day(Weather.sunny, Weather.storm);
      expect(day.hasChange, isTrue);
      expect(day.finalWeather, Weather.storm);
      expect(day.weatherAtMinute(360), Weather.sunny);
      expect(day.weatherAtMinute(839.99), Weather.sunny);
      expect(day.weatherAtMinute(840), Weather.storm);
      // After midnight the minutes go on from 1440 (plan 4.3).
      expect(day.weatherAtMinute(1440 + 300), Weather.storm);
    });

    test('a change needs the afternoon and its minute', () {
      expect(
        () => WeatherDay(
          date: _date,
          season: Season.spring,
          morning: Weather.sunny,
          afternoon: Weather.rain,
        ),
        throwsArgumentError,
      );
      expect(
        () => WeatherDay(
          date: _date,
          season: Season.spring,
          morning: Weather.sunny,
          changeMinute: 700,
        ),
        throwsArgumentError,
      );
    });

    test('it rained if there was rain or storm, in the morning or in the '
        'afternoon (RF-26)', () {
      expect(_day(Weather.rain).hadRain, isTrue);
      expect(_day(Weather.storm).hadRain, isTrue);
      expect(_day(Weather.sunny, Weather.rain).hadRain, isTrue);
      expect(_day(Weather.storm, Weather.sunny).hadRain, isTrue);
      expect(_day(Weather.sunny).hadRain, isFalse);
      expect(_day(Weather.snow, Weather.fog).hadRain, isFalse);
      expect(_day(Weather.cloudy, Weather.snow).hadRain, isFalse);
    });

    test('two days with the same values are equal', () {
      expect(
        _day(Weather.sunny, Weather.rain),
        _day(Weather.sunny, Weather.rain),
      );
      expect(_day(Weather.sunny), isNot(_day(Weather.sunny, Weather.rain)));
    });
  });
}
