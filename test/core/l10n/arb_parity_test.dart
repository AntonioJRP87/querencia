import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'arb_parity.dart';

void main() {
  group('compareArbs', () {
    test('accepts two files with the same keys and placeholders', () {
      expect(
        compareArbs(
          {
            '@@locale': 'es',
            'hello': 'Hola {name}',
            '@hello': <String, Object>{},
          },
          {'@@locale': 'en', 'hello': 'Hello {name}'},
        ),
        isEmpty,
      );
    });

    test('reports a key missing in the second file', () {
      final problems = compareArbs(
        {'a': 'A', 'b': 'B'},
        {'a': 'A'},
      );

      expect(problems, hasLength(1));
      expect(problems.single, contains('b'));
      expect(problems.single, contains('missing'));
    });

    test('reports a key missing in the first file', () {
      final problems = compareArbs(
        {'a': 'A'},
        {'a': 'A', 'c': 'C'},
      );

      expect(problems, hasLength(1));
      expect(problems.single, contains('c'));
    });

    test('reports different placeholders', () {
      final problems = compareArbs(
        {'hello': 'Hola {nombre}'},
        {'hello': 'Hello {name}'},
      );

      expect(problems, hasLength(1));
      expect(problems.single, contains('hello'));
      expect(problems.single, contains('placeholders'));
    });

    test('compares the argument of plurals and selects', () {
      const es = '{n, plural, =1{1 paso} other{{n} pasos}}';
      const en = '{n, plural, =1{1 step} other{{n} steps}}';

      expect(compareArbs({'steps': es}, {'steps': en}), isEmpty);
      expect(
        compareArbs({'steps': es}, {'steps': '{count, plural, other{x}}'}),
        hasLength(1),
      );
    });

    test('ignores metadata entries', () {
      expect(
        compareArbs(
          {
            '@@locale': 'es',
            'a': 'A',
            '@a': {'description': 'x'},
          },
          {'@@locale': 'en', 'a': 'A'},
        ),
        isEmpty,
      );
    });
  });

  group('app ARB files', () {
    Map<String, dynamic> load(String name) =>
        jsonDecode(File('lib/core/l10n/arb/$name').readAsStringSync())
            as Map<String, dynamic>;

    test('app_es.arb and app_en.arb have the same keys and placeholders', () {
      final problems = compareArbs(load('app_es.arb'), load('app_en.arb'));

      expect(problems, isEmpty, reason: problems.join('\n'));
    });

    test('contain the keys of the provisional screen', () {
      for (final name in ['app_es.arb', 'app_en.arb']) {
        final arb = load(name);
        expect(arb['appTitle'], isA<String>(), reason: name);
        expect(arb['placeholderComingSoon'], isA<String>(), reason: name);
      }
    });
  });
}
