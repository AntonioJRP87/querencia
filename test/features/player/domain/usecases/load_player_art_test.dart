import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/entities/player_look_art.dart';
import 'package:querencia/features/player/domain/usecases/load_player_catalog.dart';
import 'package:querencia/features/player/domain/usecases/load_player_clip_art.dart';
import 'package:querencia/features/player/domain/usecases/load_player_look_art.dart';

import '../../../../support/mock_player_repository.dart';

void main() {
  late MockPlayerRepository repository;

  setUpAll(() => registerFallbackValue(const PlayerLayer.body('s1')));

  /// Serves the test sheet of every layer and the bytes of every atlas,
  /// except where [sheets] says otherwise.
  void serveArt({Map<PlayerLayer, SpriteSheet> sheets = const {}}) {
    when(() => repository.loadSheet(any())).thenAnswer((invocation) async {
      final layer = invocation.positionalArguments.first as PlayerLayer;
      return right(sheets[layer] ?? testLayerSheet(layer));
    });
    when(() => repository.loadAtlas(any(), any())).thenAnswer(
      (invocation) async =>
          right(testAtlasBytes(invocation.positionalArguments[1] as String)),
    );
  }

  Set<String> filesOf(PlayerLayerArt art) => art.atlasBytes.keys.toSet();

  setUp(() => repository = MockPlayerRepository());

  group('LoadPlayerCatalog', () {
    test('gives the catalog that the repository reads', () async {
      when(
        () => repository.loadCatalog(),
      ).thenAnswer((_) async => right(testPlayerCatalog));

      final result = await LoadPlayerCatalog(repository: repository)(
        const NoParams(),
      );

      expect(result, right<Failure, Object>(testPlayerCatalog));
    });

    test('gives the failure of an invalid catalog as it is', () async {
      const failure = PlayerCatalogFailure([
        DesignDataIssue(file: 'player_catalog.json', path: 'fps', reason: 'x'),
      ]);
      when(
        () => repository.loadCatalog(),
      ).thenAnswer((_) async => left(failure));

      final result = await LoadPlayerCatalog(repository: repository)(
        const NoParams(),
      );

      expect(result.getLeft().toNullable(), failure);
    });

    test('an empty catalog is a failure, never an empty player', () async {
      const failure = EmptyPlayerCatalogFailure('player_catalog.json');
      when(
        () => repository.loadCatalog(),
      ).thenAnswer((_) async => left(failure));

      final result = await LoadPlayerCatalog(repository: repository)(
        const NoParams(),
      );

      expect(result.getLeft().toNullable(), failure);
    });

    test('an error that the repository throws becomes a failure', () async {
      when(() => repository.loadCatalog()).thenThrow(StateError('boom'));

      final result = await LoadPlayerCatalog(repository: repository)(
        const NoParams(),
      );

      expect(result.getLeft().toNullable(), isA<UnexpectedFailure>());
    });
  });

  group('LoadPlayerLookArt', () {
    Future<Either<Failure, PlayerLookArt>> load({bool tired = false}) =>
        LoadPlayerLookArt(repository: repository)(
          LoadPlayerLookArtParams(
            catalog: testPlayerCatalog,
            look: testPlayerLook,
            tired: tired,
          ),
        );

    test('loads the sheet of every layer of the look and the atlases of '
        'rest, walk and run', () async {
      serveArt();

      final art = (await load()).getOrElse((f) => fail('$f'));

      expect(art.look, testPlayerLook);
      expect(art.tired, isFalse);
      expect(art.layers.map((l) => l.layer), testPlayerLookLayers);
      for (final layer in art.layers) {
        expect(layer.sheet, testLayerSheet(layer.layer));
        expect(filesOf(layer), {
          testAtlasFile(layer.layer, PlayerAnimation.idle),
          testAtlasFile(layer.layer, PlayerAnimation.walk),
          testAtlasFile(layer.layer, PlayerAnimation.run),
        });
        final file = testAtlasFile(layer.layer, PlayerAnimation.idle);
        expect(layer.atlasBytes[file], testAtlasBytes(file));
      }
      expect(art.sheets.keys, testPlayerLookLayers);
    });

    test('without energy, walking without energy takes the place of '
        'walking', () async {
      serveArt();

      final art = (await load(tired: true)).getOrElse((f) => fail('$f'));

      expect(art.tired, isTrue);
      expect(filesOf(art.layers.first), {
        testAtlasFile(art.layers.first.layer, PlayerAnimation.idle),
        testAtlasFile(art.layers.first.layer, PlayerAnimation.walkTired),
        testAtlasFile(art.layers.first.layer, PlayerAnimation.run),
      });
    });

    test('each atlas is read once, though several clips use it', () async {
      serveArt();

      await load();

      verify(
        () => repository.loadAtlas(
          const PlayerLayer.body('s1'),
          testAtlasFile(const PlayerLayer.body('s1'), PlayerAnimation.idle),
        ),
      ).called(1);
    });

    test('an empty frame has no atlas to read', () async {
      const features = PlayerLayer.features('s1');
      serveArt(
        sheets: {features: testLayerSheet(features, emptyFrames: true)},
      );

      final art = (await load()).getOrElse((f) => fail('$f'));

      expect(art.layers[1].atlasBytes, isEmpty);
    });

    test('a sheet that cannot be read is the failure of its layer', () async {
      serveArt();
      const hair = PlayerLayer.hair('short', 's1');
      const failure = PlayerArtFailure(hair, 'cannot be read');
      when(
        () => repository.loadSheet(hair),
      ).thenAnswer((_) async => left(failure));

      final result = await load();

      expect(result.getLeft().toNullable(), failure);
    });

    test('an atlas that cannot be read is the failure of its layer', () async {
      serveArt();
      const outfit = PlayerLayer.outfit('workwear', 's1');
      const failure = PlayerArtFailure(outfit, 'cannot be read');
      when(
        () => repository.loadAtlas(outfit, any()),
      ).thenAnswer((_) async => left(failure));

      final result = await load();

      expect(result.getLeft().toNullable(), failure);
    });

    test('a sheet without an animation of the clip names the layer and the '
        'animation', () async {
      const body = PlayerLayer.body('s1');
      serveArt(
        sheets: {
          body: testLayerSheet(
            body,
            animations: {
              PlayerAnimation.idle: 3,
              PlayerAnimation.walk: 4,
            },
          ),
        },
      );

      final failure =
          (await load()).getLeft().toNullable()! as PlayerArtFailure;

      expect(failure.layer, body);
      expect(failure.detail, contains('run'));
    });

    test('a clip with another number of frames than the catalog is the '
        'failure of its layer', () async {
      const body = PlayerLayer.body('s1');
      serveArt(
        sheets: {
          body: testLayerSheet(
            body,
            animations: {...testPlayerFrames, PlayerAnimation.walk: 7},
          ),
        },
      );

      final failure =
          (await load()).getLeft().toNullable()! as PlayerArtFailure;

      expect(failure.layer, body);
      expect(failure.detail, contains('walk'));
      expect(failure.detail, contains('7'));
    });

    test('a sheet of another model is the failure of its layer', () async {
      const body = PlayerLayer.body('s1');
      serveArt(sheets: {body: testLayerSheet(body, model: 'player-body-s2')});

      final failure =
          (await load()).getLeft().toNullable()! as PlayerArtFailure;

      expect(failure.layer, body);
      expect(failure.detail, contains('player-body-s2'));
    });

    test('a sheet with other frames per second is the failure of its '
        'layer', () async {
      const body = PlayerLayer.body('s1');
      serveArt(sheets: {body: testLayerSheet(body, fps: 24)});

      final failure =
          (await load()).getLeft().toNullable()! as PlayerArtFailure;

      expect(failure.layer, body);
      expect(failure.detail, contains('24'));
    });

    test('a frame in an atlas that the sheet does not declare is the failure '
        'of its layer', () async {
      const body = PlayerLayer.body('s1');
      final sheet = testLayerSheet(body);
      serveArt(
        sheets: {
          body: SpriteSheet(
            model: sheet.model,
            fps: sheet.fps,
            canvas: sheet.canvas,
            directions: sheet.directions,
            atlases: sheet.atlases.skip(1).toList(),
            animations: sheet.animations,
          ),
        },
      );

      final failure =
          (await load()).getLeft().toNullable()! as PlayerArtFailure;

      expect(failure.layer, body);
      expect(failure.detail, contains('player-body-s1_idle'));
    });

    test('a frame outside its atlas is the failure of its layer', () async {
      const body = PlayerLayer.body('s1');
      final sheet = testLayerSheet(body);
      serveArt(
        sheets: {
          body: SpriteSheet(
            model: sheet.model,
            fps: sheet.fps,
            canvas: sheet.canvas,
            directions: sheet.directions,
            atlases: [
              for (final atlas in sheet.atlases)
                SpriteAtlasRef(
                  name: atlas.name,
                  file: atlas.file,
                  width: 8,
                  height: 8,
                ),
            ],
            animations: sheet.animations,
          ),
        },
      );

      final failure =
          (await load()).getLeft().toNullable()! as PlayerArtFailure;

      expect(failure.layer, body);
      expect(failure.detail, contains('outside'));
    });

    test('an error that the repository throws becomes a failure', () async {
      when(() => repository.loadSheet(any())).thenThrow(StateError('boom'));

      final result = await load();

      expect(result.getLeft().toNullable(), isA<UnexpectedFailure>());
    });
  });

  group('LoadPlayerClipArt', () {
    Future<Either<Failure, PlayerClipArt>> load(
      PlayerAnimation animation, {
      AnimalFacing facing = AnimalFacing.se,
      String? tool,
      Map<PlayerLayer, SpriteSheet> sheets = const {},
    }) => LoadPlayerClipArt(repository: repository)(
      LoadPlayerClipArtParams(
        catalog: testPlayerCatalog,
        look: testPlayerLook,
        animation: animation,
        facing: facing,
        tool: tool,
        sheets: sheets,
      ),
    );

    test('loads the atlases of the layers of a clip in one direction, with '
        'the tool by default', () async {
      serveArt();

      final clip = (await load(
        PlayerAnimation.dig,
      )).getOrElse((f) => fail('$f'));

      expect(clip.animation, PlayerAnimation.dig);
      expect(clip.facing, AnimalFacing.se);
      expect(clip.layers.map((l) => l.layer), [
        ...testPlayerLookLayers,
        const PlayerLayer.tool('hoe'),
      ]);
      for (final layer in clip.layers) {
        expect(filesOf(layer), {
          testAtlasFile(layer.layer, PlayerAnimation.dig),
        });
      }
    });

    test('takes the tool asked for', () async {
      serveArt();

      final clip = (await load(
        PlayerAnimation.dig,
        tool: 'spade',
      )).getOrElse((f) => fail('$f'));

      expect(clip.layers.last.layer, const PlayerLayer.tool('spade'));
    });

    test('a tool that the animation does not use is a failure', () async {
      serveArt();

      final result = await load(PlayerAnimation.pet, tool: 'hoe');

      expect(
        result.getLeft().toNullable(),
        const InvalidToolFailure(PlayerAnimation.pet, 'hoe'),
      );
      verifyNever(() => repository.loadSheet(any()));
    });

    test('an animation that the catalog does not have is a failure', () async {
      serveArt();

      final result = await load(PlayerAnimation.sleep);

      expect(result.getLeft().toNullable(), isA<UnexpectedFailure>());
    });

    test('uses the sheets it is given and reads only the others', () async {
      serveArt();
      final known = {
        for (final layer in testPlayerLookLayers) layer: testLayerSheet(layer),
      };

      await load(PlayerAnimation.dig, sheets: known);

      verify(
        () => repository.loadSheet(const PlayerLayer.tool('hoe')),
      ).called(1);
      verifyNever(() => repository.loadSheet(const PlayerLayer.body('s1')));
    });

    test('a missing atlas of the tool is the failure of the tool', () async {
      serveArt();
      const tool = PlayerLayer.tool('hoe');
      const failure = PlayerArtFailure(tool, 'cannot be read');
      when(
        () => repository.loadAtlas(tool, any()),
      ).thenAnswer((_) async => left(failure));

      final result = await load(PlayerAnimation.dig);

      expect(result.getLeft().toNullable(), failure);
    });

    test('a layer without the direction asked for names the layer', () async {
      const body = PlayerLayer.body('s1');
      final sheet = testLayerSheet(body);
      final dig = sheet.animations['dig']!;
      serveArt(
        sheets: {
          body: SpriteSheet(
            model: sheet.model,
            fps: sheet.fps,
            canvas: sheet.canvas,
            directions: sheet.directions,
            atlases: sheet.atlases,
            animations: {
              ...sheet.animations,
              'dig': SpriteAnimation(
                name: 'dig',
                loop: false,
                frames: {...dig.frames}..remove('se'),
              ),
            },
          ),
        },
      );

      final failure =
          (await load(PlayerAnimation.dig)).getLeft().toNullable()!
              as PlayerArtFailure;

      expect(failure.layer, body);
      expect(failure.detail, contains('se'));
    });

    test('an error that the repository throws becomes a failure', () async {
      serveArt();
      when(
        () => repository.loadAtlas(any(), any()),
      ).thenAnswer((_) async => throw StateError('boom'));

      final result = await load(PlayerAnimation.dig);

      expect(result.getLeft().toNullable(), isA<UnexpectedFailure>());
    });
  });

  test('the art keeps the bytes as they were read', () {
    final bytes = Uint8List.fromList([1, 2, 3]);
    final art = PlayerLayerArt(
      layer: const PlayerLayer.body('s1'),
      sheet: testLayerSheet(const PlayerLayer.body('s1')),
      atlasBytes: {'a.png': bytes},
    );

    expect(art.atlasBytes['a.png'], same(bytes));
    expect(
      art,
      isNot(
        equals(
          PlayerLayerArt(
            layer: const PlayerLayer.body('s1'),
            sheet: testLayerSheet(const PlayerLayer.body('s1')),
            atlasBytes: const {},
          ),
        ),
      ),
    );
  });
}
