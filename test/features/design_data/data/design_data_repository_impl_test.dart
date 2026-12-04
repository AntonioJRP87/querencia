import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/design_data/data/datasources/asset_design_data_source.dart';
import 'package:querencia/features/design_data/data/repositories/design_data_repository_impl.dart';
import 'package:querencia/features/design_data/domain/entities/design_collection.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/design_data/domain/usecases/validate_design_data.dart';

import '../../../support/fake_app_logger.dart';
import '../../../support/fake_asset_bundle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAppLogger logger;

  setUp(() => logger = FakeAppLogger());

  DesignDataRepositoryImpl repositoryOn(Map<String, String> texts) =>
      DesignDataRepositoryImpl(
        source: AssetDesignDataSource(bundle: FakeAssetBundle(texts)),
        logger: logger,
      );

  group('the collections', () {
    test('are the seven collections and the five rules files', () {
      expect(
        DesignCollection.values.map((c) => c.fileName),
        [
          'animals.json',
          'crops.json',
          'recipes.json',
          'prices.json',
          'neighbors.json',
          'schedules.json',
          'quests.json',
          'time_rules.json',
          'map_rules.json',
          'controls_rules.json',
          'camera_rules.json',
          'action_rules.json',
        ],
      );
    });
  });

  group('loadDocument', () {
    test('reads and decodes the data file of the collection', () async {
      final bundle = FakeAssetBundle({
        'assets/data/animals.json': '{"schemaVersion": 1, "items": []}',
      });
      final repository = DesignDataRepositoryImpl(
        source: AssetDesignDataSource(bundle: bundle),
        logger: logger,
      );

      final result = await repository.loadDocument(DesignCollection.animals);

      expect(result.getRight().toNullable(), {
        'schemaVersion': 1,
        'items': <Object?>[],
      });
      expect(bundle.requested, ['assets/data/animals.json']);
      expect(logger.calls, isEmpty);
    });

    test('the time rules come from their own file', () async {
      final bundle = FakeAssetBundle({
        'assets/data/time_rules.json': '{"stepMinutes": 15}',
      });
      final repository = DesignDataRepositoryImpl(
        source: AssetDesignDataSource(bundle: bundle),
        logger: logger,
      );

      await repository.loadDocument(DesignCollection.timeRules);

      expect(bundle.requested, ['assets/data/time_rules.json']);
    });

    test('JSON that is not valid is an issue of that file', () async {
      final result = await repositoryOn({
        'assets/data/crops.json': '{ "items": [',
      }).loadDocument(DesignCollection.crops);

      final failure = result.getLeft().toNullable()! as DesignDataFailure;
      expect(failure.issues, hasLength(1));
      expect(failure.issues.single.file, 'crops.json');
      expect(failure.issues.single.path, '');
      expect(failure.issues.single.reason, startsWith('is not valid JSON'));
    });

    test(
      'a file that cannot be read is a storage failure, and is logged',
      () async {
        final result = await repositoryOn(
          {},
        ).loadDocument(DesignCollection.recipes);

        expect(result.getLeft().toNullable(), isA<StorageFailure>());
        expect(logger.errors, hasLength(1));
      },
    );
  });

  group('loadSchema', () {
    test('reads the schema of the collection', () async {
      final bundle = FakeAssetBundle({
        'assets/data/schemas/prices.schema.json': '{"type": "object"}',
      });
      final repository = DesignDataRepositoryImpl(
        source: AssetDesignDataSource(bundle: bundle),
        logger: logger,
      );

      final result = await repository.loadSchema(DesignCollection.prices);

      expect(result.getRight().toNullable(), {'type': 'object'});
      expect(bundle.requested, ['assets/data/schemas/prices.schema.json']);
    });

    test(
      'a schema that is not valid JSON is an issue of the schema file',
      () async {
        final result = await repositoryOn({
          'assets/data/schemas/prices.schema.json': 'nope',
        }).loadSchema(DesignCollection.prices);

        final failure = result.getLeft().toNullable()! as DesignDataFailure;
        expect(failure.issues.single.file, 'schemas/prices.schema.json');
        expect(failure.issues.single.reason, startsWith('is not valid JSON'));
      },
    );

    test(
      'a schema that is not an object is an issue of the schema file',
      () async {
        final result = await repositoryOn({
          'assets/data/schemas/prices.schema.json': '[1, 2]',
        }).loadSchema(DesignCollection.prices);

        expect(
          result.getLeft().toNullable(),
          const DesignDataFailure([
            DesignDataIssue(
              file: 'schemas/prices.schema.json',
              path: '',
              reason: 'must be a JSON object',
            ),
          ]),
        );
      },
    );

    test('a schema that cannot be read is a storage failure', () async {
      final result = await repositoryOn(
        {},
      ).loadSchema(DesignCollection.quests);

      expect(result.getLeft().toNullable(), isA<StorageFailure>());
      expect(logger.errors, hasLength(1));
    });
  });

  group('with the real files of the game', () {
    test('every collection is valid', () async {
      final validate = ValidateDesignData(
        DesignDataRepositoryImpl(
          source: AssetDesignDataSource(),
          logger: logger,
        ),
      );

      final result = await validate(const NoParams());

      expect(result.isRight(), isTrue, reason: '${result.getLeft()}');
      expect(logger.calls, isEmpty);
    });
  });
}
