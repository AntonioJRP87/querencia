import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/l10n/locale_resolver.dart';

void main() {
  const supported = [Locale('es'), Locale('en')];

  group('resolveAppLocale', () {
    test('keeps Spanish', () {
      expect(resolveAppLocale(const Locale('es'), supported), supported.first);
    });

    test('keeps English', () {
      expect(resolveAppLocale(const Locale('en'), supported), supported.last);
    });

    test('matches the language and ignores the country', () {
      expect(
        resolveAppLocale(const Locale('es', 'MX'), supported),
        const Locale('es'),
      );
      expect(
        resolveAppLocale(const Locale('en', 'GB'), supported),
        const Locale('en'),
      );
    });

    test('falls back to English for any other language', () {
      expect(
        resolveAppLocale(const Locale('fr'), supported),
        const Locale('en'),
      );
      expect(
        resolveAppLocale(const Locale('de', 'DE'), supported),
        const Locale('en'),
      );
    });

    test('falls back to English when the device gives no locale', () {
      expect(resolveAppLocale(null, supported), const Locale('en'));
    });
  });
}
