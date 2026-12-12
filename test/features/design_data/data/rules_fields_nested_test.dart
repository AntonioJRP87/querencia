import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/design_data/data/datasources/rules_file_reader.dart';

import '../../../support/fake_asset_bundle.dart';

Future<RulesFields> fieldsOf(String json) async {
  final reader = RulesFileReader(
    fileName: 'x.json',
    bundle: FakeAssetBundle({'assets/data/x.json': json}),
  );
  return (await reader.read()).toNullable()!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('a text', () {
    test('that is not empty is read', () async {
      final fields = await fieldsOf('{"id": "dog"}');
      expect(fields.nonEmptyString('id'), 'dog');
      expect(fields.hasIssues, isFalse);
    });

    test('that is empty, blank, a number or missing is an issue', () async {
      final fields = await fieldsOf('{"a": "", "b": "  ", "c": 3}');
      for (final key in ['a', 'b', 'c', 'd']) {
        expect(fields.nonEmptyString(key), isNull);
      }
      expect(fields.issues.map((i) => '${i.path}: ${i.reason}'), [
        'a: must be a text that is not empty',
        'b: must be a text that is not empty',
        'c: must be a text that is not empty',
        'd: is required',
      ]);
    });
  });

  group('an object inside', () {
    test('gives its values and writes its issues with the path', () async {
      final fields = await fieldsOf('{"rules": {"fps": 12, "zoom": -1}}');
      final rules = fields.nested('rules')!;

      expect(rules.positiveInt('fps'), 12);
      expect(rules.positiveNumber('zoom'), isNull);
      expect(rules.positiveNumber('gone'), isNull);
      expect(fields.issues.map((i) => i.path), ['rules.zoom', 'rules.gone']);
      expect(rules.issues, same(fields.issues));
    });

    test('that is missing or is not an object is an issue', () async {
      final fields = await fieldsOf('{"rules": 3}');
      expect(fields.nested('rules'), isNull);
      expect(fields.nested('gone'), isNull);
      expect(fields.issues.map((i) => i.reason), [
        'must be an object',
        'is required',
      ]);
    });

    test('lists the names of its fields', () async {
      final fields = await fieldsOf('{"a": 1, "b": 2}');
      expect(fields.keys, ['a', 'b']);
    });
  });

  group('a list of objects', () {
    test('gives each one with its index in the issues', () async {
      final fields = await fieldsOf('{"animals": [{"id": "dog"}, {"id": ""}]}');
      final animals = fields.objects('animals')!;

      expect(animals, hasLength(2));
      expect(animals[0].nonEmptyString('id'), 'dog');
      expect(animals[1].nonEmptyString('id'), isNull);
      expect(fields.issues.single.path, 'animals[1].id');
    });

    test('leaves out an item that is not an object, with an issue', () async {
      final fields = await fieldsOf('{"animals": [{"id": "dog"}, 5]}');
      expect(fields.objects('animals'), hasLength(1));
      expect(fields.issues.single.path, 'animals[1]');
      expect(fields.issues.single.reason, 'must be an object');
    });

    test('that is missing or is not a list is an issue', () async {
      final fields = await fieldsOf('{"animals": {}}');
      expect(fields.objects('animals'), isNull);
      expect(fields.objects('gone'), isNull);
      expect(fields.issues, hasLength(2));
    });
  });

  group('true or false', () {
    test('is read', () async {
      final fields = await fieldsOf('{"a": true, "b": false}');
      expect(fields.boolean('a'), isTrue);
      expect(fields.boolean('b'), isFalse);
      expect(fields.hasIssues, isFalse);
    });

    test('a text, a number or a missing value is an issue', () async {
      final fields = await fieldsOf('{"a": "yes", "b": 1}');
      for (final key in ['a', 'b', 'c']) {
        expect(fields.boolean(key), isNull);
      }
      expect(fields.issues.map((i) => '${i.path}: ${i.reason}'), [
        'a: must be true or false',
        'b: must be true or false',
        'c: is required',
      ]);
    });
  });

  group('a value looked at', () {
    test('is given as it is, without an issue when it is missing', () async {
      final fields = await fieldsOf('{"a": [1], "b": null}');
      expect(fields.peek('a'), [1]);
      expect(fields.peek('b'), isNull);
      expect(fields.peek('c'), isNull);
      expect(fields.hasIssues, isFalse);
    });
  });
}
