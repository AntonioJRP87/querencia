import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_blend.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/services/weather_timeline.dart';

const _date = LocalDate(2027, 4, 2);

// The day before ends in storm; today is sunny and changes to rain at 14:00.
final WeatherDay _previous = WeatherDay(
  date: _date.previous,
  season: Season.spring,
  morning: Weather.cloudy,
  afternoon: Weather.storm,
  changeMinute: 700,
);
final WeatherDay _today = WeatherDay(
  date: _date,
  season: Season.spring,
  morning: Weather.sunny,
  afternoon: Weather.rain,
  changeMinute: 14 * 60,
);

/// The default weather rules, with a fade of 10 minutes.
const _timeline = WeatherTimeline(WorldTimeDefaults.weather);

DateTime _at(int hour, int minute, [int second = 0, int day = 2]) =>
    DateTime(2027, 4, day, hour, minute, second);

WeatherBlend _blend(DateTime time, {WeatherDay? previous}) =>
    _timeline.blendAt(time, today: _today, previous: previous ?? _previous);

void main() {
  group('weatherDateOf: the weather day starts at 06:00 (plan 4.3)', () {
    test('before 06:00 it is still the weather day of the day before', () {
      expect(_timeline.weatherDateOf(_at(0, 0)), _date.previous);
      expect(_timeline.weatherDateOf(_at(5, 59, 59)), _date.previous);
    });

    test('from 06:00 it is the weather day of the date', () {
      expect(_timeline.weatherDateOf(_at(6, 0)), _date);
      expect(_timeline.weatherDateOf(_at(23, 59, 59)), _date);
    });
  });

  group('blendAt', () {
    test('at 06:00 the weather passes from the end of the day before to '
        'the morning, in 10 minutes (RF-16, RF-28)', () {
      expect(
        _blend(_at(6, 0)),
        const WeatherBlend(Weather.storm, Weather.sunny, 0),
      );
      expect(
        _blend(_at(6, 5)),
        const WeatherBlend(Weather.storm, Weather.sunny, 0.5),
      );
      expect(_blend(_at(6, 10)), const WeatherBlend.still(Weather.sunny));
    });

    test('without a day before there is nothing to fade from', () {
      expect(
        _timeline.blendAt(_at(6, 5), today: _today, previous: null),
        const WeatherBlend.still(Weather.sunny),
      );
    });

    test('at the minute of the change the afternoon fades in, in 10 '
        'minutes (RF-16, RF-28)', () {
      expect(_blend(_at(13, 59)), const WeatherBlend.still(Weather.sunny));
      expect(
        _blend(_at(14, 0)),
        const WeatherBlend(Weather.sunny, Weather.rain, 0),
      );
      expect(
        _blend(_at(14, 2, 30)),
        const WeatherBlend(Weather.sunny, Weather.rain, 0.25),
      );
      expect(_blend(_at(14, 10)), const WeatherBlend.still(Weather.rain));
    });

    test('after midnight it is still the afternoon of the weather day, '
        'until 06:00', () {
      expect(_blend(_at(0, 0, 0, 3)), const WeatherBlend.still(Weather.rain));
      expect(_blend(_at(5, 59, 59, 3)), const WeatherBlend.still(Weather.rain));
    });

    test('a day without a change keeps its weather', () {
      final day = WeatherDay(
        date: _date,
        season: Season.spring,
        morning: Weather.fog,
      );
      expect(
        _timeline.blendAt(_at(15, 0), today: day, previous: _previous),
        const WeatherBlend.still(Weather.fog),
      );
    });
  });

  group('changes of time (plan 4.3)', () {
    test('a day of 23 hours: if 06:00 does not exist, the weather day '
        'starts at the first hour after it, without its fade', () {
      // The clock jumps from 05:59 to 07:00.
      final before = DateTime(2027, 4, 2, 5, 59);
      final after = DateTime(2027, 4, 2, 7);
      expect(_timeline.weatherDateOf(before), _date.previous);
      expect(_timeline.weatherDateOf(after), _date);
      expect(_blend(after), const WeatherBlend.still(Weather.sunny));
    });

    test('a day of 25 hours: the hour from 05:00 repeated is twice the '
        'end of the day before, and the day changes the first time 06:00 '
        'comes', () {
      final first = DateTime(2027, 10, 31, 5, 30);
      final again = DateTime(2027, 10, 31, 5, 30);
      expect(_timeline.weatherDateOf(first), const LocalDate(2027, 10, 30));
      expect(_timeline.weatherDateOf(again), const LocalDate(2027, 10, 30));
      expect(
        _timeline.weatherDateOf(DateTime(2027, 10, 31, 6)),
        const LocalDate(2027, 10, 31),
      );
    });

    test('a new time zone after the minute of the change shows the '
        'afternoon, at the point of its fade (RF-29)', () {
      expect(_blend(_at(13, 55)), const WeatherBlend.still(Weather.sunny));
      // An hour more in the new zone.
      expect(
        _blend(_at(14, 5)),
        const WeatherBlend(Weather.sunny, Weather.rain, 0.5),
      );
      expect(_blend(_at(14, 55)), const WeatherBlend.still(Weather.rain));
    });

    test('a new time zone that goes back before 06:00 goes back to the '
        'weather day before', () {
      expect(_timeline.weatherDateOf(_at(6, 30)), _date);
      expect(_timeline.weatherDateOf(_at(5, 30)), _date.previous);
    });
  });
}
