import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';

void main() {
  group('AppLanguage', () {
    test('is Spanish or English', () {
      expect(AppLanguage.values, [AppLanguage.es, AppLanguage.en]);
    });

    test('has the language code of each', () {
      expect(AppLanguage.es.code, 'es');
      expect(AppLanguage.en.code, 'en');
    });
  });

  group('AppLanguage.fromCode', () {
    test('finds each language by its code', () {
      expect(AppLanguage.fromCode('es'), AppLanguage.es);
      expect(AppLanguage.fromCode('en'), AppLanguage.en);
    });

    test('treats no code as no choice', () {
      expect(AppLanguage.fromCode(null), isNull);
    });

    test('treats an unknown code as no choice', () {
      for (final code in ['fr', 'ES', 'es-ES', '', ' es', 'spanish']) {
        expect(AppLanguage.fromCode(code), isNull, reason: '"$code"');
      }
    });
  });
}
