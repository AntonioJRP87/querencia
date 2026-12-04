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

  group('plurals of the debug menu', () {
    test('Spanish: skipping and simulating one day or many', () {
      expect(es.debugSkipDays(0), 'Saltar 0 días');
      expect(es.debugSkipDays(1), 'Saltar 1 día');
      expect(es.debugSkipDays(3), 'Saltar 3 días');
      expect(es.debugSimulateAbsence(1), 'Simular una ausencia de 1 día');
      expect(es.debugSimulateAbsence(3), 'Simular una ausencia de 3 días');
    });

    test('English: skipping and simulating one day or many', () {
      expect(en.debugSkipDays(0), 'Skip 0 days');
      expect(en.debugSkipDays(1), 'Skip 1 day');
      expect(en.debugSkipDays(3), 'Skip 3 days');
      expect(en.debugSimulateAbsence(1), 'Simulate an absence of 1 day');
      expect(en.debugSimulateAbsence(3), 'Simulate an absence of 3 days');
    });

    test('the speed carries the factor', () {
      expect(es.debugSpeedValue(60), '×60');
      expect(en.debugSpeedValue(1440), '×1440');
    });

    test('the other texts exist in both languages', () {
      for (final texts in [es, en]) {
        for (final text in [
          texts.homeTestOpenDebug,
          texts.debugMenuTitle,
          texts.debugSpeedLabel,
          texts.debugAbsenceDone,
          texts.debugLanguageLabel,
        ]) {
          expect(text.trim(), isNotEmpty);
        }
      }
      expect(es.debugMenuTitle, isNot(en.debugMenuTitle));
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

  group('the texts a player reads when the game cannot start', () {
    // docs/tono-y-personajes.pdf: a notice up to 28 characters, a dialogue
    // balloon up to 120.
    test('the titles are short notices: 28 characters at most', () {
      for (final texts in [es, en]) {
        expect(texts.errorGenericTitle.length, lessThanOrEqualTo(28));
        expect(texts.errorStorageTitle.length, lessThanOrEqualTo(28));
      }
    });

    test('the messages fit a balloon: 120 characters at most', () {
      for (final texts in [es, en]) {
        expect(texts.errorGenericBody.length, lessThanOrEqualTo(120));
        expect(texts.errorStorageBody.length, lessThanOrEqualTo(120));
      }
    });

    test('the storage message still says the data was not touched', () {
      expect(es.errorStorageBody, contains('no se han modificado'));
      expect(en.errorStorageBody, contains('has not been changed'));
    });
  });

  group('the texts of the test map', () {
    // Button up to 14 characters, notice up to 28, dialogue up to 120.
    test('the button fits 14 characters', () {
      for (final texts in [es, en]) {
        expect(texts.mapTestOpen.length, lessThanOrEqualTo(14));
      }
    });

    test('the notices fit 28 characters', () {
      for (final texts in [es, en]) {
        expect(texts.mapTestLoading.length, lessThanOrEqualTo(28));
        expect(texts.errorMapTitle.length, lessThanOrEqualTo(28));
      }
    });

    test('the message fits a balloon: 120 characters', () {
      for (final texts in [es, en]) {
        expect(texts.errorMapBody.length, lessThanOrEqualTo(120));
      }
    });

    test('they exist in both languages and are different', () {
      expect(es.mapTestOpen, isNot(en.mapTestOpen));
      expect(es.mapTestLoading, isNot(en.mapTestLoading));
      expect(es.errorMapTitle, isNot(en.errorMapTitle));
      expect(es.errorMapBody, isNot(en.errorMapBody));
    });
  });

  group('the texts of the big map and of the side of the joystick', () {
    // Button up to 14 characters, notice up to 28, dialogue up to 120.
    test('the buttons fit 14 characters', () {
      for (final texts in [es, en]) {
        expect(texts.bigMapOpen.length, lessThanOrEqualTo(14));
        expect(texts.joystickSideLeft.length, lessThanOrEqualTo(14));
        expect(texts.joystickSideRight.length, lessThanOrEqualTo(14));
      }
    });

    test('the label fits a notice: 28 characters', () {
      for (final texts in [es, en]) {
        expect(texts.joystickSideLabel.length, lessThanOrEqualTo(28));
      }
    });

    test('they have text in both languages', () {
      for (final texts in [es, en]) {
        for (final text in [
          texts.bigMapOpen,
          texts.joystickSideLabel,
          texts.joystickSideLeft,
          texts.joystickSideRight,
        ]) {
          expect(text.trim(), isNotEmpty);
        }
      }
    });

    test('they are different in Spanish and English', () {
      expect(es.bigMapOpen, isNot(en.bigMapOpen));
      expect(es.joystickSideLabel, isNot(en.joystickSideLabel));
      expect(es.joystickSideLeft, isNot(en.joystickSideLeft));
      expect(es.joystickSideRight, isNot(en.joystickSideRight));
    });

    test('the two sides are told apart in each language', () {
      expect(es.joystickSideLeft, isNot(es.joystickSideRight));
      expect(en.joystickSideLeft, isNot(en.joystickSideRight));
    });

    test('the big map does not take the name of the test map', () {
      expect(es.bigMapOpen, isNot(es.mapTestOpen));
      expect(en.bigMapOpen, isNot(en.mapTestOpen));
    });
  });
}
