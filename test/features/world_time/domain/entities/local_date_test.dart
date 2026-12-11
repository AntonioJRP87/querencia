import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';

void main() {
  group('LocalDate', () {
    test('of takes the local calendar fields of a time, ignoring the hour', () {
      expect(
        LocalDate.of(DateTime(2026, 12, 21, 23, 59, 59)),
        const LocalDate(2026, 12, 21),
      );
      expect(
        LocalDate.of(DateTime(2027)),
        const LocalDate(2027, 1, 1),
      );
    });

    test('dayNumber counts days since 1970-01-01', () {
      expect(const LocalDate(1970, 1, 1).dayNumber, 0);
      expect(const LocalDate(1970, 1, 2).dayNumber, 1);
      expect(const LocalDate(1969, 12, 31).dayNumber, -1);
      expect(const LocalDate(2000, 3, 1).dayNumber, 11017);
    });

    test('fromDayNumber is the inverse of dayNumber', () {
      for (final date in const [
        LocalDate(1970, 1, 1),
        LocalDate(2024, 2, 29),
        LocalDate(2026, 12, 31),
        LocalDate(2100, 3, 1),
      ]) {
        expect(LocalDate.fromDayNumber(date.dayNumber), date);
      }
    });

    test('next and previous cross months, years and leap days', () {
      expect(const LocalDate(2024, 2, 28).next, const LocalDate(2024, 2, 29));
      expect(const LocalDate(2024, 2, 29).next, const LocalDate(2024, 3, 1));
      expect(const LocalDate(2025, 2, 28).next, const LocalDate(2025, 3, 1));
      expect(const LocalDate(2026, 12, 31).next, const LocalDate(2027, 1, 1));
      expect(
        const LocalDate(2027, 1, 1).previous,
        const LocalDate(2026, 12, 31),
      );
      expect(
        const LocalDate(2024, 3, 1).previous,
        const LocalDate(2024, 2, 29),
      );
    });

    test('dates compare by day', () {
      const a = LocalDate(2026, 3, 19);
      const b = LocalDate(2026, 3, 20);
      expect(a.compareTo(b), lessThan(0));
      expect(b.compareTo(a), greaterThan(0));
      expect(a.compareTo(const LocalDate(2026, 3, 19)), 0);
      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect(a.isAfter(a), isFalse);
    });

    test('toString is year-month-day with leading zeros', () {
      expect(const LocalDate(2026, 3, 5).toString(), '2026-03-05');
    });

    test('a date that does not exist is rejected', () {
      expect(() => LocalDate.checked(2025, 2, 29), throwsArgumentError);
      expect(() => LocalDate.checked(2026, 13, 1), throwsArgumentError);
      expect(() => LocalDate.checked(2026, 4, 31), throwsArgumentError);
      expect(LocalDate.checked(2024, 2, 29), const LocalDate(2024, 2, 29));
    });
  });

  group('MonthDay', () {
    test('compares by month and then by day', () {
      expect(
        const MonthDay(3, 20).compareTo(const MonthDay(3, 21)),
        lessThan(0),
      );
      expect(
        const MonthDay(12, 21).compareTo(const MonthDay(6, 21)),
        greaterThan(0),
      );
      expect(const MonthDay(6, 21).compareTo(const MonthDay(6, 21)), 0);
    });

    test('of takes the month and day of a date', () {
      expect(MonthDay.of(const LocalDate(2026, 9, 23)), const MonthDay(9, 23));
    });
  });
}
