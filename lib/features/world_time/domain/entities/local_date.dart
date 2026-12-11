import 'package:equatable/equatable.dart';

/// A day of the calendar, without time of day and without time zone.
///
/// The seasons and the weather go by the calendar day of the device, so they
/// are worked out from these fields and never from an instant: a day that
/// lasts 23 or 25 hours because of a change of time is still one day.
class LocalDate extends Equatable implements Comparable<LocalDate> {
  /// Creates the day [year]-[month]-[day]. The fields are not checked: use
  /// [LocalDate.checked] for values that come from outside.
  const LocalDate(this.year, this.month, this.day);

  /// Creates the day [year]-[month]-[day], or throws an [ArgumentError] if
  /// that day does not exist (a 29 February outside a leap year, a 31 April).
  factory LocalDate.checked(int year, int month, int day) {
    final date = LocalDate(year, month, day);
    final normalized = LocalDate.fromDayNumber(date.dayNumber);
    if (normalized != date) {
      throw ArgumentError('The date $date does not exist');
    }
    return date;
  }

  /// The day of the local calendar fields of [time]; the time of day is
  /// ignored.
  factory LocalDate.of(DateTime time) =>
      LocalDate(time.year, time.month, time.day);

  /// The day that is [dayNumber] days after 1970-01-01.
  factory LocalDate.fromDayNumber(int dayNumber) {
    final utc = DateTime.utc(1970).add(Duration(days: dayNumber));
    return LocalDate(utc.year, utc.month, utc.day);
  }

  /// The year.
  final int year;

  /// The month, from 1 to 12.
  final int month;

  /// The day of the month, from 1.
  final int day;

  /// Days since 1970-01-01 (negative before it). Two dates one day apart
  /// differ by exactly 1, whatever the time zone or the changes of time.
  int get dayNumber =>
      DateTime.utc(year, month, day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// The day after this one.
  LocalDate get next => LocalDate.fromDayNumber(dayNumber + 1);

  /// The day before this one.
  LocalDate get previous => LocalDate.fromDayNumber(dayNumber - 1);

  /// Whether this day comes before [other].
  bool isBefore(LocalDate other) => compareTo(other) < 0;

  /// Whether this day comes after [other].
  bool isAfter(LocalDate other) => compareTo(other) > 0;

  @override
  int compareTo(LocalDate other) => dayNumber.compareTo(other.dayNumber);

  @override
  List<Object?> get props => [year, month, day];

  @override
  bool get stringify => false;

  @override
  String toString() {
    String two(int value) => value.toString().padLeft(2, '0');
    return '$year-${two(month)}-${two(day)}';
  }
}

/// A day of the year, the same every year: the month and the day of the
/// month.
class MonthDay extends Equatable implements Comparable<MonthDay> {
  /// Creates the day [day] of the month [month].
  const MonthDay(this.month, this.day);

  /// The month and day of [date].
  factory MonthDay.of(LocalDate date) => MonthDay(date.month, date.day);

  /// The month, from 1 to 12.
  final int month;

  /// The day of the month, from 1.
  final int day;

  @override
  int compareTo(MonthDay other) =>
      month != other.month ? month - other.month : day - other.day;

  @override
  List<Object?> get props => [month, day];
}
