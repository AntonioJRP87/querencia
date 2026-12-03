import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';

void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('plural of caught up steps', () {
    test('Spanish: none, one and many', () {
      expect(es.homeTestCatchUpSteps(0), 'Sin pasos que recuperar');
      expect(es.homeTestCatchUpSteps(1), '1 paso recuperado');
      expect(es.homeTestCatchUpSteps(3), '3 pasos recuperados');
    });

    test('English: none, one and many', () {
      expect(en.homeTestCatchUpSteps(0), 'No steps to catch up');
      expect(en.homeTestCatchUpSteps(1), '1 step caught up');
      expect(en.homeTestCatchUpSteps(3), '3 steps caught up');
    });

    test('uses the number it is given for any amount', () {
      expect(es.homeTestCatchUpSteps(5760), '5760 pasos recuperados');
      expect(en.homeTestCatchUpSteps(96), '96 steps caught up');
    });
  });

  group('placeholders', () {
    test('the game time carries the time', () {
      expect(es.homeTestGameTime('13:05'), 'Hora de juego: 13:05');
      expect(en.homeTestGameTime('1:05 PM'), 'Game time: 1:05 PM');
    });

    test('the last played text carries the date', () {
      expect(
        es.homeTestLastPlayed('10/3/2026'),
        'Última vez jugada: 10/3/2026',
      );
      expect(en.homeTestLastPlayed('3/10/2026'), 'Last played: 3/10/2026');
    });

    test('the coins text carries the amount', () {
      expect(es.coinsAmount('1.250'), '1.250 monedas');
      expect(en.coinsAmount('1,250'), '1,250 coins');
    });
  });

  group('language names', () {
    test('are written in their own language in both', () {
      for (final texts in [es, en]) {
        expect(texts.languageSpanish, 'Español');
        expect(texts.languageEnglish, 'English');
      }
    });
  });

  group('every text of the start and the test screen', () {
    test('exists and is not empty in both languages', () {
      for (final texts in [es, en]) {
        for (final text in [
          texts.startupLoading,
          texts.errorGenericTitle,
          texts.errorGenericBody,
          texts.errorStorageTitle,
          texts.errorStorageBody,
          texts.homeTestTitle,
          texts.homeTestNeverPlayed,
          texts.homeTestCatchUpCapped,
          texts.homeTestClockWentBack,
        ]) {
          expect(text.trim(), isNotEmpty);
        }
      }
    });

    test('the languages do not share the same texts', () {
      expect(es.startupLoading, isNot(en.startupLoading));
      expect(es.errorStorageTitle, isNot(en.errorStorageTitle));
      expect(es.homeTestNeverPlayed, isNot(en.homeTestNeverPlayed));
    });
  });
}
