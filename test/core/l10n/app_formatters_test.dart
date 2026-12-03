import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:querencia/core/l10n/app_formatters.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
    await initializeDateFormatting('en');
  });

  const es = Locale('es');
  const en = Locale('en');
  final spanish = AppFormatters(es);
  final english = AppFormatters(en);
  final moment = DateTime(2026, 3, 10, 13, 5);

  group('date', () {
    test('is day first in Spanish and month first in English', () {
      expect(spanish.date(moment), '10/3/2026');
      expect(english.date(moment), '3/10/2026');
    });

    test('gives different text in each language', () {
      expect(spanish.date(moment), isNot(english.date(moment)));
    });
  });

  group('time', () {
    test('is 24 hours in Spanish', () {
      expect(spanish.time(moment), '13:05');
    });

    test('is 12 hours with AM or PM in English', () {
      expect(english.time(moment), matches(RegExp(r'^1:05\sPM$')));
      expect(
        english.time(DateTime(2026, 3, 10, 0, 30)),
        matches(RegExp(r'^12:30\sAM$')),
      );
    });

    test('gives different text in each language', () {
      expect(spanish.time(moment), isNot(english.time(moment)));
    });
  });

  group('dateTime', () {
    test('puts the date and the time together in each language', () {
      expect(spanish.dateTime(moment), contains('10/3/2026'));
      expect(spanish.dateTime(moment), contains('13:05'));
      expect(english.dateTime(moment), contains('3/10/2026'));
      expect(english.dateTime(moment), contains('PM'));
    });
  });

  group('dateTimeWithSeconds', () {
    final withSeconds = DateTime(2026, 3, 10, 13, 5, 9);

    test('puts the date and the time with seconds together in Spanish', () {
      expect(spanish.dateTimeWithSeconds(withSeconds), contains('10/3/2026'));
      expect(spanish.dateTimeWithSeconds(withSeconds), contains('13:05:09'));
    });

    test('puts the date and the time with seconds together in English', () {
      expect(english.dateTimeWithSeconds(withSeconds), contains('3/10/2026'));
      expect(
        english.dateTimeWithSeconds(withSeconds),
        matches(RegExp(r'1:05:09\sPM$')),
      );
    });

    test('changes every second', () {
      expect(
        spanish.dateTimeWithSeconds(withSeconds),
        isNot(
          spanish.dateTimeWithSeconds(
            withSeconds.add(const Duration(seconds: 1)),
          ),
        ),
      );
    });
  });

  group('number', () {
    test(
      'groups thousands with a dot and decimals with a comma in Spanish',
      () {
        expect(spanish.number(12345), '12.345');
        expect(spanish.number(1234567.5), '1.234.567,5');
      },
    );

    test(
      'groups thousands with a comma and decimals with a dot in English',
      () {
        expect(english.number(12345), '12,345');
        expect(english.number(1234567.5), '1,234,567.5');
      },
    );

    test('keeps small numbers and zero as they are', () {
      for (final formatters in [spanish, english]) {
        expect(formatters.number(0), '0');
        expect(formatters.number(7), '7');
      }
    });

    test('formats negative numbers', () {
      expect(spanish.number(-12345), '-12.345');
      expect(english.number(-12345), '-12,345');
    });
  });

  group('coins (the money of the game)', () {
    test('is the formatted number followed by the translated word', () {
      expect(
        spanish.coins(lookupAppLocalizations(es), 12345),
        '12.345 monedas',
      );
      expect(english.coins(lookupAppLocalizations(en), 12345), '12,345 coins');
    });

    test('works for zero', () {
      expect(spanish.coins(lookupAppLocalizations(es), 0), '0 monedas');
      expect(english.coins(lookupAppLocalizations(en), 0), '0 coins');
    });
  });

  group('a locale with a country', () {
    test('formats like its language', () {
      expect(AppFormatters(const Locale('es', 'MX')).number(12345), '12,345');
      expect(AppFormatters(const Locale('en', 'US')).date(moment), '3/10/2026');
    });
  });
}
