import 'package:equatable/equatable.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';

/// A season with its first and last day.
class SeasonBounds extends Equatable {
  /// Creates the bounds of [season], from [first] to [last], both included.
  const SeasonBounds({
    required this.season,
    required this.first,
    required this.last,
  });

  /// The season.
  final Season season;

  /// Its first day.
  final LocalDate first;

  /// Its last day.
  final LocalDate last;

  @override
  List<Object?> get props => [season, first, last];
}

/// Says which season a day is in, following the real calendar.
///
/// The seasons are given by the day each one starts in the north. Every
/// season lasts until the day before the next one starts; the one that starts
/// last in the year goes on into the next year. In the south the dates are
/// the same and each season is the opposite one.
class SeasonCalendar {
  /// Creates the calendar from the day each season starts in the north.
  ///
  /// [northStarts] must have the four seasons on four different days; the
  /// rules are checked when they are read, so here it is only asserted.
  const SeasonCalendar(this.northStarts);

  /// The day each season starts in the north.
  final Map<Season, MonthDay> northStarts;

  /// The season of [date] in [hemisphere].
  Season seasonOf(LocalDate date, Hemisphere hemisphere) =>
      bounds(date, hemisphere).season;

  /// The season of [date] in [hemisphere], with its first and last day.
  SeasonBounds bounds(LocalDate date, Hemisphere hemisphere) {
    assert(
      northStarts.length == Season.values.length &&
          northStarts.values.toSet().length == Season.values.length,
      'The four seasons must start on four different days',
    );
    final ordered = northStarts.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final today = MonthDay.of(date);

    // The season that started last on or before this day of the year; before
    // the first start of the year, the last one of the year before goes on.
    var index = ordered.lastIndexWhere(
      (start) => start.value.compareTo(today) <= 0,
    );
    var startYear = date.year;
    if (index < 0) {
      index = ordered.length - 1;
      startYear--;
    }

    final start = ordered[index];
    final nextIndex = (index + 1) % ordered.length;
    final nextYear = nextIndex == 0 ? startYear + 1 : startYear;
    final next = ordered[nextIndex].value;

    final north = start.key;
    return SeasonBounds(
      season: hemisphere == Hemisphere.north ? north : north.opposite,
      first: LocalDate(startYear, start.value.month, start.value.day),
      last: LocalDate(nextYear, next.month, next.day).previous,
    );
  }
}
