import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/animal_art/data/datasources/animal_art_source.dart';
import 'package:querencia/features/animal_art/data/datasources/animal_catalog_source.dart';
import 'package:querencia/features/animal_art/data/repositories/animal_art_repository_impl.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';

import '../../../support/fake_app_logger.dart';
import '../../../support/fake_asset_bundle.dart';
import '../../../support/sprite_sheet_json.dart';

class _ExplodingBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => throw StateError('disk on fire');
}

class _ThrowingCatalogSource extends AnimalCatalogSource {
  @override
  Future<Either<Failure, AnimalCatalog>> load() =>
      throw StateError('nobody expected');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final catalogText = File('assets/data/animal_art.json').readAsStringSync();
  final png = Uint8List.fromList([137, 80, 78, 71, 1, 2, 3]);

  late FakeAppLogger logger;

  AnimalArtRepositoryImpl repositoryOf(AssetBundle bundle) =>
      AnimalArtRepositoryImpl(
        catalogSource: AnimalCatalogSource(bundle: bundle),
        artSource: AnimalArtSource(bundle: bundle),
        logger: logger,
      );

  FakeAssetBundle bundle({Map<String, String>? texts}) => FakeAssetBundle(
    {
      'assets/data/animal_art.json': catalogText,
      'assets/sprites/dog/dog.json': spriteSheetJson(),
      ...?texts,
    },
    binary: {
      'assets/sprites/dog/dog_body_00.png': ByteData.sublistView(png),
    },
  );

  setUp(() => logger = FakeAppLogger());

  group('the paths of the art', () {
    test('are the folder of the model with its JSON and its atlases', () {
      expect(AnimalArtSource.sheetPath('dog'), 'assets/sprites/dog/dog.json');
      expect(
        AnimalArtSource.atlasPath('dog', 'dog_body_00.png'),
        'assets/sprites/dog/dog_body_00.png',
      );
    });
  });

  group('the catalog', () {
    test('comes from animal_art.json', () async {
      final catalog = (await repositoryOf(
        bundle(),
      ).loadCatalog()).toNullable()!;
      expect(catalog.animals.map((a) => a.id), ['dog', 'hen', 'player']);
    });

    test('with something wrong in the file is given as it is', () async {
      final repository = repositoryOf(
        FakeAssetBundle({'assets/data/animal_art.json': '{oops'}),
      );
      final failure = (await repository.loadCatalog()).getLeft().toNullable()!;
      expect(failure, isA<DesignDataFailure>());
    });

    test('that cannot be read is an issue of the file', () async {
      final failure = (await repositoryOf(
        _ExplodingBundle(),
      ).loadCatalog()).getLeft().toNullable()!;

      expect(failure, isA<DesignDataFailure>());
      expect(
        (failure as DesignDataFailure).issues.single.file,
        'animal_art.json',
      );
    });

    test(
      'that makes its source throw is an issue of the file, logged',
      () async {
        final repository = AnimalArtRepositoryImpl(
          catalogSource: _ThrowingCatalogSource(),
          artSource: AnimalArtSource(bundle: bundle()),
          logger: logger,
        );
        final failure =
            (await repository.loadCatalog()).getLeft().toNullable()!
                as DesignDataFailure;

        expect(failure.issues.single.file, 'animal_art.json');
        expect(failure.issues.single.reason, contains('nobody expected'));
        expect(logger.errors, hasLength(1));
      },
    );
  });

  group('the sheet of a model', () {
    test('is read and parsed from its folder', () async {
      final sheet = (await repositoryOf(
        bundle(),
      ).loadSheet('dog')).toNullable()!;
      expect(sheet.model, 'dog');
      expect(sheet.animations.keys, ['idle', 'walk']);
    });

    test(
      'that is not there is a missing file with the path and the model',
      () async {
        final failure =
            (await repositoryOf(
                  bundle(),
                ).loadSheet('hen')).getLeft().toNullable()!
                as AnimalArtFailure;

        expect(failure.problem, AnimalArtProblem.missingFile);
        expect(failure.model, 'hen');
        expect(failure.message, contains('assets/sprites/hen/hen.json'));
        expect(logger.errors, hasLength(1));
      },
    );

    test('with a format that is not 1 is a wrong format', () async {
      final repository = repositoryOf(
        bundle(
          texts: {'assets/sprites/dog/dog.json': spriteSheetJson(format: '2')},
        ),
      );
      final failure =
          (await repository.loadSheet('dog')).getLeft().toNullable()!
              as AnimalArtFailure;
      expect(failure.problem, AnimalArtProblem.wrongFormat);
    });
  });

  group('an atlas', () {
    test('is read as bytes, untouched', () async {
      final bytes = (await repositoryOf(
        bundle(),
      ).loadAtlas('dog', 'dog_body_00.png')).toNullable()!;
      expect(bytes, png);
    });

    test('that is not there is a missing file with the path', () async {
      final failure =
          (await repositoryOf(
                bundle(),
              ).loadAtlas('dog', 'dog_body_09.png')).getLeft().toNullable()!
              as AnimalArtFailure;

      expect(failure.problem, AnimalArtProblem.missingFile);
      expect(failure.message, contains('assets/sprites/dog/dog_body_09.png'));
    });
  });
}
