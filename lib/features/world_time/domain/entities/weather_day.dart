import 'package:equatable/equatable.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';

/// The weather of one weather day: from 06:00 of [date] to 06:00 of the
/// next day (spec 009).
///
/// It has the weather of the morning and, if it changes once, the weather of
/// the afternoon and the minute of the change.
class WeatherDay extends Equatable {
  /// Creates the day. A change needs both [afternoon] and [changeMinute].
  WeatherDay({
    required this.date,
    required this.season,
    required this.morning,
    this.afternoon,
    this.changeMinute,
  }) {
    if ((afternoon == null) != (changeMinute == null)) {
      throw ArgumentError(
        'A change needs both the afternoon and its minute '
        '(afternoon: $afternoon, changeMinute: $changeMinute)',
      );
    }
  }

  /// The date on which the weather day starts, at 06:00.
  final LocalDate date;

  /// The season of the weather day, which decided its weather.
  final Season season;

  /// The weather from 06:00.
  final Weather morning;

  /// The weather from [changeMinute], if the day changes.
  final Weather? afternoon;

  /// Minute of [date] at which the weather changes, if it does.
  final int? changeMinute;

  /// Whether the weather changes once during the day.
  bool get hasChange => afternoon != null;

  /// The weather at the end of the day.
  Weather get finalWeather => afternoon ?? morning;

  /// Whether it rained (rain or storm, in the morning or in the afternoon):
  /// what the garden asks (RF-26).
  bool get hadRain => morning.isRain || (afternoon?.isRain ?? false);

  /// The weather at [minute], counted from 00:00 of [date] (after midnight
  /// it goes on from 1440).
  Weather weatherAtMinute(double minute) {
    final change = changeMinute;
    if (change != null && minute >= change) return afternoon!;
    return morning;
  }

  @override
  List<Object?> get props => [date, season, morning, afternoon, changeMinute];
}
