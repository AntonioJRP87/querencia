import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const keys = ['actionEnter', 'actionPickUp', 'actionPet', 'actionUse'];

  Map<String, dynamic> read(String language) =>
      jsonDecode(File('lib/core/l10n/arb/app_$language.arb').readAsStringSync())
          as Map<String, dynamic>;

  final es = read('es');
  final en = read('en');

  for (final key in keys) {
    test('$key exists in es and en, from 1 to 14 characters', () {
      for (final arb in [es, en]) {
        final text = arb[key];
        expect(text, isA<String>());
        expect((text as String).trim(), isNotEmpty);
        expect(text.length, lessThanOrEqualTo(14));
      }
    });
  }

  test('the keys of the rules in the real json are the four of the arb', () {
    final rules =
        jsonDecode(File('assets/data/action_rules.json').readAsStringSync())
            as Map<String, dynamic>;
    final used = <String>{
      (rules['useAction'] as Map<String, dynamic>)['textKey'] as String,
      for (final a in rules['actions'] as List<dynamic>)
        (a as Map<String, dynamic>)['textKey'] as String,
    };
    expect(used, keys.toSet());
  });
}
