import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/weather_blend.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// Which weather day an instant belongs to and how the weather fades
/// (spec 009, RF-16, RF-28, RF-29, plan 4.3).
///
/// It works with the fields of the local clock, never with the length of
/// the day: a day of 23 or 25 hours by a change of time comes out on its
/// own, and so does a new time zone.
class WeatherTimeline {
  /// Creates the timeline with the [rules] of the weather (for the fade).
  const WeatherTimeline(this.rules);

  /// The hour at which a weather day starts (spec 009, Definitions).
  static const dayStartHour = 6;

  /// The rules of the weather.
  final WeatherRules rules;

  /// The date of the weather day of [time]: before 06:00 it is still the
  /// one of the day before.
  LocalDate weatherDateOf(DateTime time) {
    final date = LocalDate.of(time);
    return time.hour < dayStartHour ? date.previous : date;
  }

  /// Minutes of [time] counted from 00:00 of [weatherDate], with fraction:
  /// after midnight they go on from 1440.
  double elapsedMinutes(DateTime time, LocalDate weatherDate) {
    final minutes =
        time.hour * 60 +
        time.minute +
        time.second / 60 +
        time.millisecond / 60000 +
        time.microsecond / 60000000;
    return LocalDate.of(time) == weatherDate
        ? minutes
        : minutes + Duration.minutesPerDay;
  }

  /// The weather seen at [time], whose weather day is [today]. [previous]
  /// is the weather day before, to fade from at 06:00; without it there is
  /// nothing to fade from.
  WeatherBlend blendAt(
    DateTime time, {
    required WeatherDay today,
    required WeatherDay? previous,
  }) {
    final minute = elapsedMinutes(time, today.date);
    final fade = rules.fadeMinutes;
    final change = today.changeMinute;
    if (change != null && minute >= change && minute < change + fade) {
      return WeatherBlend(
        today.morning,
        today.afternoon!,
        (minute - change) / fade,
      );
    }
    const start = dayStartHour * 60;
    if (previous != null && minute >= start && minute < start + fade) {
      return WeatherBlend(
        previous.finalWeather,
        today.morning,
        (minute - start) / fade,
      );
    }
    return WeatherBlend.still(today.weatherAtMinute(minute));
  }
}
