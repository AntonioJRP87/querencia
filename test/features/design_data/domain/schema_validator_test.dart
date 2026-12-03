import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/design_data/domain/validation/schema_validator.dart';

void main() {
  const validator = SchemaValidator();

  /// Schema of a collection: a version and a list of items with a name and a
  /// price.
  const schema = <String, Object?>{
    'type': 'object',
    'required': ['schemaVersion', 'items'],
    'additionalProperties': false,
    'properties': {
      'schemaVersion': {'type': 'integer', 'minimum': 1},
      'items': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': ['name', 'price'],
          'additionalProperties': false,
          'properties': {
            'name': {'type': 'string'},
            'price': {'type': 'integer', 'minimum': 0, 'maximum': 1000},
            'kind': {
              'type': 'string',
              'enum': ['hen', 'goat'],
            },
          },
        },
      },
    },
  };

  Map<String, Object?> document({List<Object?>? items, Object? version = 1}) =>
      {
        'schemaVersion': version,
        'items':
            items ??
            [
              {'name': 'Hen', 'price': 10, 'kind': 'hen'},
            ],
      };

  List<DesignDataIssue> validate(Object? doc, {Map<String, Object?>? with_}) =>
      validator.validate(
        file: 'animals.json',
        document: doc,
        schema: with_ ?? schema,
      );

  DesignDataIssue issue(String path, String reason) =>
      DesignDataIssue(file: 'animals.json', path: path, reason: reason);

  group('a valid document', () {
    test('has no issues', () {
      expect(validate(document()), isEmpty);
    });

    test('with an empty list of items has no issues', () {
      expect(validate(document(items: [])), isEmpty);
    });

    test('with optional fields missing has no issues', () {
      expect(
        validate(
          document(
            items: [
              {'name': 'Goat', 'price': 0},
            ],
          ),
        ),
        isEmpty,
      );
    });

    test('accepts the limits of minimum and maximum', () {
      expect(
        validate(
          document(
            items: [
              {'name': 'a', 'price': 0},
              {'name': 'b', 'price': 1000},
            ],
          ),
        ),
        isEmpty,
      );
    });
  });

  group('type', () {
    test('a string where an integer is expected', () {
      expect(
        validate(document(version: 'one')),
        [issue('schemaVersion', 'must be of type integer but is string')],
      );
    });

    test('a decimal where an integer is expected', () {
      expect(
        validate(
          document(
            items: [
              {'name': 'a', 'price': 1.5},
            ],
          ),
        ),
        [issue('items[0].price', 'must be of type integer but is number')],
      );
    });

    test('an object where a list is expected', () {
      expect(
        validate({'schemaVersion': 1, 'items': <String, Object?>{}}),
        [issue('items', 'must be of type array but is object')],
      );
    });

    test('a list where the object is expected, at the root', () {
      expect(
        validate(<Object?>[]),
        [issue('', 'must be of type object but is array')],
      );
    });

    test('null, boolean and number are named in the reason', () {
      expect(
        validate(document(items: [null])),
        [issue('items[0]', 'must be of type object but is null')],
      );
      expect(
        validate(
          document(
            items: [
              {'name': true, 'price': 1},
            ],
          ),
        ),
        [issue('items[0].name', 'must be of type string but is boolean')],
      );
    });

    test('number accepts integers and decimals', () {
      const numberSchema = <String, Object?>{'type': 'number'};
      expect(validate(3, with_: numberSchema), isEmpty);
      expect(validate(3.5, with_: numberSchema), isEmpty);
      expect(
        validate('3', with_: numberSchema),
        [issue('', 'must be of type number but is string')],
      );
    });

    test('boolean and null types', () {
      expect(validate(true, with_: const {'type': 'boolean'}), isEmpty);
      expect(validate(null, with_: const {'type': 'null'}), isEmpty);
      expect(
        validate(1, with_: const {'type': 'boolean'}),
        [issue('', 'must be of type boolean but is integer')],
      );
    });
  });

  group('required', () {
    test('a missing field names the field', () {
      expect(
        validate(
          document(
            items: [
              {'name': 'Hen'},
            ],
          ),
        ),
        [issue('items[0].price', 'is required')],
      );
    });

    test('a missing field at the root', () {
      expect(
        validate({'items': <Object?>[]}),
        [issue('schemaVersion', 'is required')],
      );
    });
  });

  group('enum', () {
    test('a value that is not in the list', () {
      expect(
        validate(
          document(
            items: [
              {'name': 'a', 'price': 1, 'kind': 'cow'},
            ],
          ),
        ),
        [issue('items[0].kind', 'must be one of [hen, goat] but is cow')],
      );
    });
  });

  group('minimum and maximum', () {
    test('below the minimum', () {
      expect(
        validate(
          document(
            items: [
              {'name': 'a', 'price': -1},
            ],
          ),
        ),
        [issue('items[0].price', 'must be at least 0 but is -1')],
      );
    });

    test('above the maximum', () {
      expect(
        validate(
          document(
            items: [
              {'name': 'a', 'price': 1001},
            ],
          ),
        ),
        [issue('items[0].price', 'must be at most 1000 but is 1001')],
      );
    });

    test('the version below its minimum', () {
      expect(
        validate(document(version: 0)),
        [issue('schemaVersion', 'must be at least 1 but is 0')],
      );
    });
  });

  group('additionalProperties', () {
    test('a field that the schema does not know', () {
      expect(
        validate(
          document(
            items: [
              {'name': 'a', 'price': 1, 'colour': 'red'},
            ],
          ),
        ),
        [issue('items[0].colour', 'is not allowed')],
      );
    });

    test('unknown fields are fine when additionalProperties is not false', () {
      const open = <String, Object?>{
        'type': 'object',
        'properties': {
          'a': {'type': 'integer'},
        },
      };
      expect(validate({'a': 1, 'b': 2}, with_: open), isEmpty);
    });
  });

  group('several issues', () {
    test('are all reported, in document order', () {
      final issues = validate({
        'schemaVersion': 0,
        'items': [
          {'name': 5, 'price': 2000, 'colour': 'red'},
          {'price': 1},
        ],
        'extra': true,
      });

      expect(
        issues.map((i) => '${i.path}: ${i.reason}'),
        unorderedEquals([
          'schemaVersion: must be at least 1 but is 0',
          'items[0].name: must be of type string but is integer',
          'items[0].price: must be at most 1000 but is 2000',
          'items[0].colour: is not allowed',
          'items[1].name: is required',
          'extra: is not allowed',
        ]),
      );
    });

    test('every issue carries the file name', () {
      final issues = validator.validate(
        file: 'crops.json',
        document: document(version: 'x'),
        schema: schema,
      );

      expect(issues.single.file, 'crops.json');
    });

    test('a wrong type stops the checks below it, with a single issue', () {
      expect(
        validate({'schemaVersion': 1, 'items': 'many'}),
        [issue('items', 'must be of type array but is string')],
      );
    });
  });

  group('a schema without constraints', () {
    test('accepts anything', () {
      expect(validate(<String, Object?>{'a': 1}, with_: const {}), isEmpty);
      expect(validate(null, with_: const {}), isEmpty);
    });
  });

  group('DesignDataIssue', () {
    test('compares by value and prints file, path and reason', () {
      expect(issue('a', 'b'), issue('a', 'b'));
      expect(issue('a', 'b'), isNot(issue('a', 'c')));
      expect(issue('a.b', 'is required').toString(), contains('animals.json'));
      expect(issue('a.b', 'is required').toString(), contains('a.b'));
      expect(issue('a.b', 'is required').toString(), contains('is required'));
    });
  });
}
