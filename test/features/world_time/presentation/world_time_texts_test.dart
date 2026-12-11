import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/presentation/world_time_texts.dart';

/// The texts of the world time (spec 009, RF-49): every season, weather,
/// phase of the light and hemisphere has its name in Spanish and English,
/// and no button is longer than 14 characters.
void main() {
  final es = WorldTimeTexts(lookupAppLocalizations(const Locale('es')));
  final en = WorldTimeTexts(lookupAppLocalizations(const Locale('en')));

  /// Every name of an enum, in one language: none is empty and no two are
  /// the same. They are buttons of the debug menu: 14 characters at most.
  void allNamed<T>(List<T> values, String Function(T) name) {
    final names = values.map(name).toList();
    for (final text in names) {
      expect(text.trim(), isNotEmpty);
      expect(text.length, lessThanOrEqualTo(14), reason: text);
    }
    expect(names.toSet(), hasLength(values.length));
  }

  for (final (language, texts) in [('es', es), ('en', en)]) {
    group('in $language', () {
      test('every season has a name', () {
        allNamed(Season.values, texts.season);
      });

      test('every weather has a name', () {
        allNamed(Weather.values, texts.weather);
      });

      test('every phase of the light has a name', () {
        allNamed(LightPhase.values, texts.phase);
      });

      test('every hemisphere and every preference has a name', () {
        allNamed(Hemisphere.values, texts.hemisphere);
        allNamed(HemispherePreference.values, texts.preference);
      });
    });
  }

  test('the names are the ones of the plan', () {
    expect(es.season(Season.autumn), 'Otoño');
    expect(en.season(Season.autumn), 'Autumn');
    expect(es.weather(Weather.storm), 'Tormenta');
    expect(en.weather(Weather.fog), 'Fog');
    expect(es.phase(LightPhase.dusk), 'Atardecer');
    expect(en.phase(LightPhase.dawn), 'Dawn');
    expect(es.preference(HemispherePreference.automatic), 'Automático');
    expect(es.hemisphere(Hemisphere.south), 'Sur');
    expect(en.preference(HemispherePreference.north), 'North');
  });

  test('a preference and its hemisphere have the same name', () {
    for (final texts in [es, en]) {
      expect(
        texts.preference(HemispherePreference.north),
        texts.hemisphere(Hemisphere.north),
      );
      expect(
        texts.preference(HemispherePreference.south),
        texts.hemisphere(Hemisphere.south),
      );
    }
  });

  group('the lines of the debug menu', () {
    final esTexts = lookupAppLocalizations(const Locale('es'));
    final enTexts = lookupAppLocalizations(const Locale('en'));

    // gen-l10n sorts the parameters by name, not by where they appear: each
    // line with several of them is called here in the generated order.
    test('the hemisphere: effective, then preference', () {
      expect(
        esTexts.debugHemisphereLine('Sur', 'Automático'),
        'Hemisferio: Automático · efectivo: Sur',
      );
      expect(
        enTexts.debugHemisphereLine('South', 'Automatic'),
        'Hemisphere: Automatic · in use: South',
      );
    });

    test('the region: region, then zone', () {
      expect(
        esTexts.debugRegionLine('ES', 'CET'),
        'Región: ES · zona horaria: CET',
      );
    });

    test('the season: first, last, then season', () {
      expect(
        esTexts.debugSeasonLine('21/6/2027', '22/9/2027', 'Verano'),
        'Verano: del 21/6/2027 al 22/9/2027',
      );
      expect(
        enTexts.debugSeasonLine('6/21/2027', '9/22/2027', 'Summer'),
        'Summer: from 6/21/2027 to 9/22/2027',
      );
    });

    test('the sun: sunrise, then sunset', () {
      expect(
        esTexts.debugSunLine('7:30', '20:30'),
        'Amanece 7:30 · Anochece 20:30',
      );
    });

    test('the change of weather: time, then weather', () {
      expect(
        esTexts.debugWeatherChangeLine('14:00', 'Lluvia'),
        'A las 14:00 cambia a Lluvia',
      );
      expect(
        enTexts.debugWeatherChangeLine('2:00 PM', 'Rain'),
        'At 2:00 PM it changes to Rain',
      );
    });
  });

  group('the buttons of the arb files', () {
    const buttons = [
      'seasonSpring',
      'seasonSummer',
      'seasonAutumn',
      'seasonWinter',
      'weatherSunny',
      'weatherCloudy',
      'weatherRain',
      'weatherStorm',
      'weatherSnow',
      'weatherFog',
      'hemisphereAutomatic',
      'hemisphereNorth',
      'hemisphereSouth',
      'debugForceNone',
      'mapOpenDebug',
      'measureLightOff',
      'measureLightStormNight',
    ];

    for (final language in ['es', 'en']) {
      test('no button is longer than 14 characters ($language)', () {
        final arb =
            jsonDecode(
                  File(
                    'lib/core/l10n/arb/app_$language.arb',
                  ).readAsStringSync(),
                )
                as Map<String, dynamic>;
        for (final key in buttons) {
          final text = arb[key];
          expect(text, isA<String>(), reason: key);
          expect((text as String).trim(), isNotEmpty, reason: key);
          expect(text.length, lessThanOrEqualTo(14), reason: key);
        }
      });
    }
  });
}
