import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/design_data/domain/entities/design_collection.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/design_data/domain/usecases/validate_design_data.dart';

import '../../../support/mock_design_data_repository.dart';

void main() {
  late MockDesignDataRepository repository;
  late ValidateDesignData validate;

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
          'required': ['id'],
          'properties': {
            'id': {'type': 'string'},
          },
        },
      },
    },
  };

  Map<String, Object?> good({List<Object?>? items}) => {
    'schemaVersion': 1,
    'items':
        items ??
        [
          {'id': 'example'},
        ],
  };

  /// Every collection serves `good()` and the same schema, unless changed.
  void serve({
    Map<DesignCollection, Either<Failure, Object?>> documents = const {},
    Map<DesignCollection, Either<Failure, Map<String, Object?>>> schemas =
        const {},
  }) {
    for (final collection in DesignCollection.values) {
      when(
        () => repository.loadDocument(collection),
      ).thenAnswer((_) async => documents[collection] ?? right(good()));
      when(
        () => repository.loadSchema(collection),
      ).thenAnswer((_) async => schemas[collection] ?? right(schema));
    }
  }

  setUp(() {
    repository = MockDesignDataRepository();
    validate = ValidateDesignData(repository);
  });

  test('every collection is validated', () async {
    serve();

    final result = await validate(const NoParams());

    expect(result, right<Failure, Unit>(unit));
    for (final collection in DesignCollection.values) {
      verify(() => repository.loadDocument(collection)).called(1);
      verify(() => repository.loadSchema(collection)).called(1);
    }
    expect(DesignCollection.values, hasLength(11));
  });

  test('a collection with no items is valid', () async {
    serve(documents: {DesignCollection.animals: right(good(items: []))});

    expect(await validate(const NoParams()), right<Failure, Unit>(unit));
  });

  test('an invalid collection is a design data failure', () async {
    serve(
      documents: {
        DesignCollection.crops: right(<String, Object?>{
          'schemaVersion': 0,
          'items': <Object?>[],
        }),
      },
    );

    final result = await validate(const NoParams());

    final failure = result.getLeft().toNullable()! as DesignDataFailure;
    expect(failure.issues, [
      const DesignDataIssue(
        file: 'crops.json',
        path: 'schemaVersion',
        reason: 'must be at least 1 but is 0',
      ),
    ]);
  });

  test('the issues of several files come together, in file order', () async {
    serve(
      documents: {
        DesignCollection.quests: right(<String, Object?>{
          'schemaVersion': 1,
          'items': [
            {'id': 5},
            <String, Object?>{},
          ],
        }),
        DesignCollection.animals: right(<String, Object?>{
          'items': <Object?>[],
        }),
      },
    );

    final result = await validate(const NoParams());

    final failure = result.getLeft().toNullable()! as DesignDataFailure;
    expect(
      failure.issues.map((i) => '${i.file} ${i.path}'),
      [
        'animals.json schemaVersion',
        'quests.json items[0].id',
        'quests.json items[1].id',
      ],
    );
  });

  test('a file that is not valid JSON counts as an issue and the rest '
      'are still checked', () async {
    const broken = DesignDataIssue(
      file: 'prices.json',
      path: '',
      reason: 'is not valid JSON: Unexpected end of input',
    );
    serve(
      documents: {
        DesignCollection.prices: left(const DesignDataFailure([broken])),
        DesignCollection.recipes: right(<String, Object?>{
          'items': <Object?>[],
        }),
      },
    );

    final failure =
        (await validate(const NoParams())).getLeft().toNullable()!
            as DesignDataFailure;

    expect(failure.issues, hasLength(2));
    expect(failure.issues, contains(broken));
    expect(failure.issues.map((i) => i.file), contains('recipes.json'));
  });

  test(
    'a broken schema is reported like any other design data issue',
    () async {
      const broken = DesignDataIssue(
        file: 'schemas/neighbors.schema.json',
        path: '',
        reason: 'must be a JSON object',
      );
      serve(
        schemas: {
          DesignCollection.neighbors: left(const DesignDataFailure([broken])),
        },
      );

      final failure =
          (await validate(const NoParams())).getLeft().toNullable()!
              as DesignDataFailure;

      expect(failure.issues, [broken]);
    },
  );

  test(
    'a storage error stops the validation and is returned as it is',
    () async {
      const storage = StorageFailure('The data cannot be read');
      serve(documents: {DesignCollection.schedules: left(storage)});

      final result = await validate(const NoParams());

      expect(result, left<Failure, Unit>(storage));
    },
  );
}
