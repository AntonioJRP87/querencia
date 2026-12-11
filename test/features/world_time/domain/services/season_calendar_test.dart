import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/services/season_calendar.dart';

/// The starts of the seasons in the north, from the GDD (section 5).
const Map<Season, MonthDay> _gddStarts = {
  Season.spring: MonthDay(3, 20),
  Season.summer: MonthDay(6, 21),
  Season.autumn: MonthDay(9, 23),
  Season.winter: MonthDay(12, 21),
};

void main() {
  const calendar = SeasonCalendar(_gddStarts);

  group('Season', () {
    test('opposite swaps spring with autumn and summer with winter', () {
      expect(Season.spring.opposite, Season.autumn);
      expect(Season.autumn.opposite, Season.spring);
      expect(Season.summer.opposite, Season.winter);
      expect(Season.winter.opposite, Season.summer);
    });
  });

  group('seasonOf at the frontiers (QUER-171)', () {
    // Last day of a season and first day of the next one, in the north.
    const frontiers = [
      (
        LocalDate(2026, 3, 19),
        Season.winter,
        LocalDate(2026, 3, 20),
        Season.spring,
      ),
      (
        LocalDate(2026, 6, 20),
        Season.spring,
        LocalDate(2026, 6, 21),
        Season.summer,
      ),
      (
        LocalDate(2026, 9, 22),
        Season.summer,
        LocalDate(2026, 9, 23),
        Season.autumn,
      ),
      (
        LocalDate(2026, 12, 20),
        Season.autumn,
        LocalDate(2026, 12, 21),
        Season.winter,
      ),
    ];

    for (final (last, before, first, after) in frontiers) {
      test('north: $last is $before and $first is $after', () {
        expect(calendar.seasonOf(last, Hemisphere.north), before);
        expect(calendar.seasonOf(first, Hemisphere.north), after);
      });

      test('south: $last is ${before.opposite} and $first is '
          '${after.opposite}', () {
        expect(calendar.seasonOf(last, Hemisphere.south), before.opposite);
        expect(calendar.seasonOf(first, Hemisphere.south), after.opposite);
      });

      test('the change happens between 23:59 and 00:00 of local time', () {
        final lastMinute = DateTime(last.year, last.month, last.day, 23, 59);
        final midnight = DateTime(first.year, first.month, first.day);
        expect(
          calendar.seasonOf(LocalDate.of(lastMinute), Hemisphere.north),
          before,
        );
        expect(
          calendar.seasonOf(LocalDate.of(midnight), Hemisphere.north),
          after,
        );
      });
    }
  });

  group('seasonOf through the year', () {
    test('the new year is in the middle of winter in the north', () {
      expect(
        calendar.seasonOf(const LocalDate(2026, 12, 31), Hemisphere.north),
        Season.winter,
      );
      expect(
        calendar.seasonOf(const LocalDate(2027, 1, 1), Hemisphere.north),
        Season.winter,
      );
      expect(
        calendar.seasonOf(const LocalDate(2027, 1, 1), Hemisphere.south),
        Season.summer,
      );
    });

    test('29 February is winter in the north and summer in the south', () {
      expect(
        calendar.seasonOf(const LocalDate(2028, 2, 29), Hemisphere.north),
        Season.winter,
      );
      expect(
        calendar.seasonOf(const LocalDate(2028, 2, 29), Hemisphere.south),
        Season.summer,
      );
    });

    test('every day of a year has the season of its range', () {
      var date = const LocalDate(2026, 1, 1);
      while (date.year == 2026) {
        final md = MonthDay.of(date);
        final expected = md.compareTo(const MonthDay(3, 20)) < 0
            ? Season.winter
            : md.compareTo(const MonthDay(6, 21)) < 0
            ? Season.spring
            : md.compareTo(const MonthDay(9, 23)) < 0
            ? Season.summer
            : md.compareTo(const MonthDay(12, 21)) < 0
            ? Season.autumn
            : Season.winter;
        expect(
          calendar.seasonOf(date, Hemisphere.north),
          expected,
          reason: '$date',
        );
        expect(
          calendar.seasonOf(date, Hemisphere.south),
          expected.opposite,
          reason: '$date',
        );
        date = date.next;
      }
    });

    test('starts given in another order give the same seasons', () {
      const shuffled = SeasonCalendar({
        Season.winter: MonthDay(12, 21),
        Season.summer: MonthDay(6, 21),
        Season.spring: MonthDay(3, 20),
        Season.autumn: MonthDay(9, 23),
      });
      expect(
        shuffled.seasonOf(const LocalDate(2026, 2, 1), Hemisphere.north),
        Season.winter,
      );
      expect(
        shuffled.seasonOf(const LocalDate(2026, 7, 1), Hemisphere.north),
        Season.summer,
      );
    });
  });

  group('bounds', () {
    test('a season inside one year goes from its start to the day before '
        'the next one', () {
      final bounds = calendar.bounds(
        const LocalDate(2026, 5, 1),
        Hemisphere.north,
      );
      expect(bounds.season, Season.spring);
      expect(bounds.first, const LocalDate(2026, 3, 20));
      expect(bounds.last, const LocalDate(2026, 6, 20));
    });

    test('winter crosses the new year, seen from both of its years', () {
      for (final date in const [
        LocalDate(2026, 12, 21),
        LocalDate(2026, 12, 31),
        LocalDate(2027, 1, 1),
        LocalDate(2027, 3, 19),
      ]) {
        final bounds = calendar.bounds(date, Hemisphere.north);
        expect(bounds.season, Season.winter, reason: '$date');
        expect(bounds.first, const LocalDate(2026, 12, 21), reason: '$date');
        expect(bounds.last, const LocalDate(2027, 3, 19), reason: '$date');
      }
    });

    test('the first and last days are their own bounds', () {
      final first = calendar.bounds(
        const LocalDate(2026, 9, 23),
        Hemisphere.north,
      );
      final last = calendar.bounds(
        const LocalDate(2026, 12, 20),
        Hemisphere.north,
      );
      expect(first, last);
      expect(first.first, const LocalDate(2026, 9, 23));
      expect(first.last, const LocalDate(2026, 12, 20));
    });

    test('in the south the dates are the same and the season is the '
        'opposite', () {
      final bounds = calendar.bounds(
        const LocalDate(2027, 1, 15),
        Hemisphere.south,
      );
      expect(bounds.season, Season.summer);
      expect(bounds.first, const LocalDate(2026, 12, 21));
      expect(bounds.last, const LocalDate(2027, 3, 19));
    });

    test('a leap year makes the winter one day longer', () {
      final bounds = calendar.bounds(
        const LocalDate(2028, 2, 29),
        Hemisphere.north,
      );
      expect(bounds.first, const LocalDate(2027, 12, 21));
      expect(bounds.last, const LocalDate(2028, 3, 19));
      expect(bounds.last.dayNumber - bounds.first.dayNumber, 89);
    });
  });
}
