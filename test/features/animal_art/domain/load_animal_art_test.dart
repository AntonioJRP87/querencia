import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/animal_art/data/models/sprite_sheet_parser.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_failure.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/animal_art/domain/usecases/load_animal_art.dart';

import '../../../support/animal_files_check.dart';
import '../../../support/mock_animal_art_repository.dart';
import '../../../support/sprite_sheet_json.dart';

class _Unexpected extends Failure {
  const _Unexpected() : super('boom');
}

void main() {
  late MockAnimalArtRepository repository;
  late LoadAnimalArt loadArt;
  late AnimalCatalog catalog;
  final png = Uint8List.fromList([1, 2, 3]);

  SpriteSheet sheet({
    String model = 'border-collie',
    int fps = 12,
    Map<String, int> animations = const {'idle': 2, 'walk': 3, 'run': 2},
    List<String>? directions,
  }) => const SpriteSheetParser()
      .parse(
        model,
        spriteSheetJson(
          model: model,
          fps: fps,
          animations: animations,
          directions:
              directions ?? ['s', 'sw', 'w', 'nw', 'n', 'ne', 'e', 'se'],
        ),
      )
      .toNullable()!;

  void givenSheets({SpriteSheet? dog, SpriteSheet? hen}) {
    when(() => repository.loadSheet('border-collie')).thenAnswer(
      (_) async => right(dog ?? sheet()),
    );
    when(() => repository.loadSheet('hen')).thenAnswer(
      (_) async => right(
        hen ??
            sheet(
              model: 'hen',
              animations: const {'idle': 2, 'walk': 2, 'eat': 3},
            ),
      ),
    );
  }

  setUp(() async {
    repository = MockAnimalArtRepository();
    loadArt = LoadAnimalArt(repository: repository);
    catalog = await readAnimalCatalog();
    when(
      () => repository.loadCatalog(),
    ).thenAnswer((_) async => right(catalog));
    when(
      () => repository.loadAtlas(any(), any()),
    ).thenAnswer((_) async => right(png));
    givenSheets();
  });

  Future<AnimalArtFailure> failureOf(List<String> ids) async {
    final result = await loadArt(LoadAnimalArtParams(animalIds: ids));
    return result.getLeft().toNullable()! as AnimalArtFailure;
  }

  test(
    'loads the art of the animals that are asked for, with its atlases',
    () async {
      final result = await loadArt(
        const LoadAnimalArtParams(animalIds: ['dog', 'hen']),
      );
      final set = result.toNullable()!;

      expect(set.catalog, catalog);
      expect(set.assets.keys, ['dog', 'hen']);
      expect(set.assets['dog']!.art.model, 'border-collie');
      expect(set.assets['dog']!.sheet.model, 'border-collie');
      expect(set.assets['dog']!.atlasBytes, {'border-collie_body_00.png': png});
      expect(set.assets['hen']!.atlasBytes, {'hen_body_00.png': png});
    },
  );

  test('loads only the animals that it is asked for', () async {
    final result = await loadArt(const LoadAnimalArtParams(animalIds: ['hen']));

    expect(result.toNullable()!.assets.keys, ['hen']);
    verifyNever(() => repository.loadSheet('border-collie'));
  });

  test('an animal that is not in the catalog is told by its id', () async {
    final failure = await failureOf(['dog', 'cow']);

    expect(failure.problem, AnimalArtProblem.notDeclared);
    expect(failure.model, 'cow');
  });

  test('a failure of the catalog is given as it is', () async {
    when(
      () => repository.loadCatalog(),
    ).thenAnswer((_) async => left(const _Unexpected()));
    final result = await loadArt(const LoadAnimalArtParams(animalIds: ['dog']));

    expect(result.getLeft().toNullable(), isA<_Unexpected>());
  });

  test(
    'a sheet or an atlas that fails is given as it is, naming the model',
    () async {
      const missing = AnimalArtFailure(
        AnimalArtProblem.missingFile,
        'border-collie',
        'assets/sprites/border-collie/border-collie.json is missing',
      );
      when(
        () => repository.loadSheet('border-collie'),
      ).thenAnswer((_) async => left(missing));
      expect(await failureOf(['dog']), missing);

      givenSheets();
      when(() => repository.loadAtlas('hen', any())).thenAnswer(
        (_) async => left(
          const AnimalArtFailure(
            AnimalArtProblem.missingFile,
            'hen',
            'no atlas',
          ),
        ),
      );
      final failure = await failureOf(['hen']);
      expect(failure.model, 'hen');
      expect(failure.problem, AnimalArtProblem.missingFile);
    },
  );

  test(
    'frames per second that are not the ones of the rules are told',
    () async {
      givenSheets(dog: sheet(fps: 24));
      final failure = await failureOf(['dog']);

      expect(failure.problem, AnimalArtProblem.wrongFps);
      expect(failure.model, 'border-collie');
    },
  );

  test('an animation of the animal that is not in the model is told', () async {
    givenSheets(dog: sheet(animations: const {'idle': 2, 'walk': 3}));
    final failure = await failureOf(['dog']);

    expect(failure.problem, AnimalArtProblem.missingAnimation);
    expect(failure.message, contains('run'));
  });

  test('an animation with no frames is told as missing', () async {
    givenSheets(dog: sheet(animations: const {'idle': 2, 'walk': 3, 'run': 0}));
    final failure = await failureOf(['dog']);

    expect(failure.problem, AnimalArtProblem.missingAnimation);
  });

  test(
    'animations that the animal does not use may be missing or extra',
    () async {
      // The hen has no run; the model may have more animations than it uses.
      givenSheets(
        hen: sheet(
          model: 'hen',
          animations: const {'idle': 2, 'walk': 2, 'eat': 3, 'sleep': 4},
        ),
      );
      expect(
        (await loadArt(
          const LoadAnimalArtParams(animalIds: ['hen']),
        )).isRight(),
        isTrue,
      );
    },
  );

  test('a model without the eight directions is told', () async {
    givenSheets(
      dog: sheet(directions: ['s', 'sw', 'w', 'nw']),
    );
    final failure = await failureOf(['dog']);

    expect(failure.problem, AnimalArtProblem.wrongDirections);
  });

  test(
    'a direction with another number of frames than the rest is told',
    () async {
      final broken = sheet();
      final walk = broken.animations['walk']!;
      final shorter = SpriteSheet(
        model: broken.model,
        fps: broken.fps,
        canvas: broken.canvas,
        directions: broken.directions,
        atlases: broken.atlases,
        animations: {
          ...broken.animations,
          'walk': SpriteAnimation(
            name: 'walk',
            loop: true,
            frames: {
              ...walk.frames,
              'e': walk.frames['e']!.sublist(1),
            },
          ),
        },
      );
      givenSheets(dog: shorter);
      final failure = await failureOf(['dog']);

      expect(failure.problem, AnimalArtProblem.wrongDirections);
      expect(failure.message, contains('walk'));
      expect(failure.message, contains('e'));
    },
  );

  SpriteSheet withFrame(SpriteSheet base, SpriteFrame Function(SpriteFrame) f) {
    final walk = base.animations['walk']!;
    return SpriteSheet(
      model: base.model,
      fps: base.fps,
      canvas: base.canvas,
      directions: base.directions,
      atlases: base.atlases,
      animations: {
        ...base.animations,
        'walk': SpriteAnimation(
          name: 'walk',
          loop: true,
          frames: {
            ...walk.frames,
            's': [f(walk.frames['s']!.first), ...walk.frames['s']!.skip(1)],
          },
        ),
      },
    );
  }

  test('a JSON of another model than the one of the animal is told', () async {
    givenSheets(dog: sheet(model: 'wolf'));
    final failure = await failureOf(['dog']);

    expect(failure.problem, AnimalArtProblem.invalidJson);
    expect(failure.message, contains('wolf'));
  });

  test('a frame in an atlas that the model does not declare is told', () async {
    final base = sheet();
    givenSheets(
      dog: withFrame(
        base,
        (f) => SpriteFrame(
          name: f.name,
          atlas: 'dog_body_07',
          rect: f.rect,
          offset: f.offset,
          pivotTrimmed: f.pivotTrimmed,
        ),
      ),
    );
    final failure = await failureOf(['dog']);

    expect(failure.problem, AnimalArtProblem.invalidJson);
    expect(failure.message, contains('dog_body_07'));
  });

  test('a frame that is not inside its atlas is told', () async {
    final base = sheet();
    for (final rect in [
      const PixelRect(x: 60, y: 0, width: 10, height: 12), // past the right
      const PixelRect(x: 0, y: 60, width: 10, height: 12), // past the bottom
      const PixelRect(x: -1, y: 0, width: 10, height: 12),
      const PixelRect(x: 0, y: 0, width: 0, height: 12),
    ]) {
      givenSheets(
        dog: withFrame(
          base,
          (f) => SpriteFrame(
            name: f.name,
            atlas: f.atlas,
            rect: rect,
            offset: f.offset,
            pivotTrimmed: f.pivotTrimmed,
          ),
        ),
      );
      final failure = await failureOf(['dog']);

      expect(failure.problem, AnimalArtProblem.invalidJson, reason: '$rect');
      expect(failure.message, contains('inside its atlas'), reason: '$rect');
    }
  });

  test('does not load any atlas of an animal whose sheet is wrong', () async {
    givenSheets(dog: sheet(fps: 24));
    await failureOf(['dog']);

    verifyNever(() => repository.loadAtlas(any(), any()));
  });
}
