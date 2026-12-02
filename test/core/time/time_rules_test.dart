import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/time/time_rules.dart';

void main() {
  const valid = <String, Object?>{
    'stepMinutes': 15,
    'maxCatchUpDays': 60,
    'autosaveSeconds': 30,
  };

  group('TimeRules', () {
    test('reads the three values from JSON', () {
      final rules = TimeRules.fromJson(valid);

      expect(rules.stepMinutes, 15);
      expect(rules.maxCatchUpDays, 60);
      expect(rules.autosaveSeconds, 30);
    });

    test('exposes the values as durations', () {
      final rules = TimeRules.fromJson(valid);

      expect(rules.step, const Duration(minutes: 15));
      expect(rules.maxCatchUp, const Duration(days: 60));
      expect(rules.autosaveInterval, const Duration(seconds: 30));
    });

    test('compares by value', () {
      expect(TimeRules.fromJson(valid), TimeRules.fromJson(const {...valid}));
      expect(
        TimeRules.fromJson(valid),
        isNot(
          TimeRules.fromJson(const {
            'stepMinutes': 10,
            'maxCatchUpDays': 60,
            'autosaveSeconds': 30,
          }),
        ),
      );
    });

    for (final key in valid.keys) {
      test('rejects a missing $key', () {
        final json = {...valid}..remove(key);

        expect(() => TimeRules.fromJson(json), throwsFormatException);
      });

      test('rejects a zero $key', () {
        expect(
          () => TimeRules.fromJson({...valid, key: 0}),
          throwsFormatException,
        );
      });

      test('rejects a negative $key', () {
        expect(
          () => TimeRules.fromJson({...valid, key: -5}),
          throwsFormatException,
        );
      });

      test('rejects a $key that is not an integer', () {
        for (final bad in <Object?>['15', 1.5, null, true]) {
          expect(
            () => TimeRules.fromJson({...valid, key: bad}),
            throwsFormatException,
            reason: '$key = $bad',
          );
        }
      });
    }
  });

  group('assets/data/time_rules.json', () {
    late Map<String, Object?> json;

    setUpAll(() {
      json =
          jsonDecode(File('assets/data/time_rules.json').readAsStringSync())
              as Map<String, Object?>;
    });

    test('has the three values as positive integers', () {
      for (final key in valid.keys) {
        expect(json[key], isA<int>(), reason: key);
        expect(json[key]! as int, greaterThan(0), reason: key);
      }
    });

    test('is accepted by TimeRules', () {
      expect(() => TimeRules.fromJson(json), returnsNormally);
    });

    test('is bundled with the app', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();

      expect(pubspec, contains('- assets/data/'));
    });
  });
}
