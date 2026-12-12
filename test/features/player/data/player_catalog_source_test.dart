import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/player/data/datasources/player_catalog_source.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';

import '../../../support/fake_asset_bundle.dart';

/// The real catalog of the game, decoded, to change it in each test.
Map<String, Object?> realCatalog() =>
    jsonDecode(File(PlayerCatalogSource.catalogPath).readAsStringSync())
        as Map<String, Object?>;

const _directions = ['s', 'sw', 'w', 'nw', 'n', 'ne', 'e', 'se'];

/// A full and right index of the art for [catalog].
Map<String, Object?> indexFor(Map<String, Object?> catalog) {
  final fps = catalog['fps']! as int;
  final animations = (catalog['animations']! as List)
      .cast<Map<String, Object?>>();
  Map<String, Object?> clips(Iterable<Map<String, Object?>> of) => {
    for (final a in of)
      a['id']! as String: {
        for (final d in _directions) d: ((a['seconds']! as num) * fps).round(),
      },
  };
  final full = clips(animations);
  final models = <String, Object?>{};
  for (final s in (catalog['silhouettes']! as List).cast<String>()) {
    models['player-body-$s'] = full;
    models['player-features-$s'] = full;
    for (final o in (catalog['outfits']! as List).cast<String>()) {
      models['player-outfit-$o-$s'] = full;
    }
    for (final h in (catalog['hairstyles']! as List).cast<String>()) {
      models['player-hair-$h-$s'] = full;
    }
  }
  for (final t in (catalog['tools']! as List).cast<String>()) {
    models['player-tool-$t'] = clips(
      animations.where((a) => (a['tools']! as List).contains(t)),
    );
  }
  // A copy, so that each model has its own maps to change in a test.
  return copy({'fps': fps, 'models': models});
}

/// A deep copy of [json], to change it without touching the original.
Map<String, Object?> copy(Map<String, Object?> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, Object?>;

/// An issue of the catalog, as the tests print them.
String inCatalog(String path, String reason) =>
    'player_catalog.json · $path: $reason';

/// An issue of the index of the art, as the tests print them.
String inIndex(String path, String reason) =>
    'player_art_index.json · $path: $reason';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const catalogPath = PlayerCatalogSource.catalogPath;
  const indexPath = PlayerCatalogSource.indexPath;

  PlayerCatalogSource sourceOf({String? catalog, String? index}) =>
      PlayerCatalogSource(
        bundle: FakeAssetBundle({catalogPath: ?catalog, indexPath: ?index}),
      );

  Future<Failure> failureOf(
    Map<String, Object?> catalog, {
    Map<String, Object?>? index,
  }) async {
    final result = await sourceOf(
      catalog: jsonEncode(catalog),
      index: jsonEncode(index ?? indexFor(realCatalog())),
    ).load();
    return result.getLeft().toNullable()!;
  }

  List<String> issuesOf(Failure failure) => (failure as PlayerCatalogFailure)
      .issues
      .map((i) => '${i.file} · ${i.path}: ${i.reason}')
      .toList();

  Future<List<String>> catalogIssues(Map<String, Object?> catalog) async =>
      issuesOf(await failureOf(catalog));

  Future<List<String>> indexIssues(Map<String, Object?> index) async =>
      issuesOf(await failureOf(realCatalog(), index: index));

  group('a right catalog and index', () {
    test('give the catalog of the game', () async {
      final result = await sourceOf(
        catalog: File(catalogPath).readAsStringSync(),
        index: jsonEncode(indexFor(realCatalog())),
      ).load();

      final catalog = result.getRight().toNullable()!;
      expect(catalog.fps, 12);
      expect(catalog.silhouettes, ['s1', 's2']);
      expect(catalog.skinTones, hasLength(6));
      expect(catalog.hairstyles, hasLength(8));
      expect(catalog.hairColors, hasLength(6));
      expect(catalog.outfits, hasLength(12));
      expect(catalog.tools, hasLength(8));
      expect(catalog.animations, hasLength(18));
      expect(
        catalog.defaultLook,
        const PlayerLook(
          silhouette: 's1',
          skinTone: 'tone-3',
          hairstyle: 'short',
          hairColor: 'brown',
          outfit: 'workwear',
        ),
      );
      expect(
        catalog.specOf(PlayerAnimation.dig),
        const PlayerAnimationSpec(
          animation: PlayerAnimation.dig,
          seconds: 1,
          loop: false,
          tools: ['hoe', 'spade'],
        ),
      );
      expect(
        catalog.hairColorRamp('brown')!.colors.first,
        const Rgb(0x1a, 0x0f, 0x08),
      );
    });

    test('the real catalog has no issues of its own', () async {
      final result = await sourceOf(
        catalog: File(catalogPath).readAsStringSync(),
        index: jsonEncode(indexFor(realCatalog())),
      ).load();

      expect(result.isRight(), isTrue);
    });

    test('an index with more models or clips than needed is right', () async {
      final index = indexFor(realCatalog());
      (index['models']! as Map<String, Object?>)['player-tool-axe'] = {
        'dig': {'s': 12},
      };

      final result = await sourceOf(
        catalog: jsonEncode(realCatalog()),
        index: jsonEncode(index),
      ).load();

      expect(result.isRight(), isTrue);
    });
  });

  group('files that cannot be read', () {
    test('a catalog that is missing', () async {
      final result = await sourceOf(index: '{}').load();

      expect(
        issuesOf(result.getLeft().toNullable()!).single,
        startsWith(
          'player_catalog.json · : cannot be read',
        ),
      );
    });

    test('a catalog that is not JSON, or not an object', () async {
      for (final text in ['{', '[]']) {
        final result = await sourceOf(catalog: text, index: '{}').load();

        expect(
          issuesOf(result.getLeft().toNullable()!).single,
          startsWith('player_catalog.json · : '),
          reason: text,
        );
      }
    });

    test('an index that is missing, not JSON or not an object', () async {
      for (final text in [null, '{', '[]']) {
        final result = await sourceOf(
          catalog: jsonEncode(realCatalog()),
          index: text,
        ).load();

        expect(
          issuesOf(result.getLeft().toNullable()!).single,
          startsWith('player_art_index.json · : '),
          reason: '$text',
        );
      }
    });
  });

  group('an empty catalog', () {
    test(
      'an empty object is an empty catalog, not an invisible player',
      () async {
        final failure = await failureOf({});

        expect(failure, const EmptyPlayerCatalogFailure('player_catalog.json'));
      },
    );

    test('lists with nothing in them are an empty catalog', () async {
      final failure = await failureOf({
        'fps': 12,
        'silhouettes': <Object?>[],
        'skinTones': <Object?>[],
        'hairstyles': <Object?>[],
        'hairColors': <Object?>[],
        'outfits': <Object?>[],
        'tools': <Object?>[],
        'animations': <Object?>[],
      });

      expect(failure, isA<EmptyPlayerCatalogFailure>());
    });
  });

  group('a catalog with wrong values', () {
    test('a field that is missing', () async {
      final catalog = realCatalog()..remove('outfits');

      expect(await catalogIssues(catalog), [
        inCatalog('outfits', 'is required'),
      ]);
    });

    test('ids that repeat', () async {
      final catalog = realCatalog();
      (catalog['hairstyles']! as List)[1] = 'short';
      ((catalog['hairColors']! as List)[3] as Map)['id'] = 'black';

      expect(await catalogIssues(catalog), [
        inCatalog('hairstyles[1]', 'repeats the id short'),
        inCatalog('hairColors[3].id', 'repeats the id black'),
      ]);
    });

    test('an id that is not a text, or is empty', () async {
      final catalog = realCatalog();
      (catalog['tools']! as List)[0] = 3;
      (catalog['outfits']! as List)[0] = ' ';

      expect(await catalogIssues(catalog), [
        inCatalog('outfits[0]', 'must be a text that is not empty'),
        inCatalog('tools[0]', 'must be a text that is not empty'),
      ]);
    });

    test('a number of options that is not the one of the GDD', () async {
      final catalog = realCatalog();
      (catalog['silhouettes']! as List).add('s3');
      (catalog['skinTones']! as List).removeLast();
      (catalog['outfits']! as List).removeLast();

      expect(await catalogIssues(catalog), [
        inCatalog('silhouettes', 'must have 2 items but has 3'),
        inCatalog('skinTones', 'must have 6 items but has 5'),
        inCatalog('outfits', 'must have 12 items but has 11'),
      ]);
    });

    test('an animation that is missing, unknown or repeated', () async {
      final catalog = realCatalog();
      final animations = catalog['animations']! as List;
      (animations[3] as Map)['id'] = 'ride';
      (animations[4] as Map)['id'] = 'idle';

      expect(await catalogIssues(catalog), [
        inCatalog('animations[3].id', 'is not an animation of the player'),
        inCatalog('animations[4].id', 'repeats the id idle'),
        inCatalog('animations', 'lacks walk-tired'),
        inCatalog('animations', 'lacks sleep'),
      ]);
    });

    test('a ramp of 2 or 6 colours, or with a wrong colour', () async {
      final catalog = realCatalog();
      final tones = catalog['skinTones']! as List;
      (tones[0] as Map)['ramp'] = ['#000000', '#ffffff'];
      (tones[1] as Map)['ramp'] = List.filled(6, '#808080');
      ((tones[2] as Map)['ramp'] as List)[1] = 'brown';
      ((tones[3] as Map)['ramp'] as List)[0] = '#12345';

      expect(await catalogIssues(catalog), [
        inCatalog(
          'skinTones[0].ramp',
          'must have from 3 to 5 colours but has 2',
        ),
        inCatalog(
          'skinTones[1].ramp',
          'must have from 3 to 5 colours but has 6',
        ),
        inCatalog('skinTones[2].ramp[1]', 'must be a colour #RRGGBB'),
        inCatalog('skinTones[3].ramp[0]', 'must be a colour #RRGGBB'),
      ]);
    });

    test('a ramp of 3 and one of 5 colours are right', () async {
      final catalog = realCatalog();
      final colours = catalog['hairColors']! as List;
      (colours[0] as Map)['ramp'] = ['#000000', '#808080', '#ffffff'];
      (colours[1] as Map)['ramp'] = List.filled(5, '#AbCdEf');

      final result = await sourceOf(
        catalog: jsonEncode(catalog),
        index: jsonEncode(indexFor(catalog)),
      ).load();

      expect(
        result.getRight().toNullable()!.hairColorRamp('black')!.colors,
        const [Rgb(0, 0, 0), Rgb(128, 128, 128), Rgb(255, 255, 255)],
      );
    });

    test('a tool that is not in the catalog', () async {
      final catalog = realCatalog();
      ((catalog['animations']! as List)[5] as Map)['tools'] = ['hoe', 'axe'];

      expect(await catalogIssues(catalog), [
        inCatalog('animations[5].tools[1]', 'is not a tool of the catalog'),
      ]);
    });

    test('a look by default that is not in the catalog', () async {
      final catalog = realCatalog();
      (catalog['defaultLook']! as Map)['outfit'] = 'tuxedo';
      (catalog['defaultLook']! as Map)['skinTone'] = 'brown';

      expect(await catalogIssues(catalog), [
        inCatalog('defaultLook.skinTone', 'is not a skin tone of the catalog'),
        inCatalog('defaultLook.outfit', 'is not an outfit of the catalog'),
      ]);
    });

    test('an animation played once outside 0.6 to 1.2 s', () async {
      final catalog = realCatalog();
      final animations = catalog['animations']! as List;
      (animations[6] as Map)['seconds'] = 0.5;
      (animations[7] as Map)['seconds'] = 1.25;

      expect(await catalogIssues(catalog), [
        inCatalog(
          'animations[6].seconds',
          'must be from 0.6 to 1.2 s for an animation played once',
        ),
        inCatalog(
          'animations[7].seconds',
          'must be from 0.6 to 1.2 s for an animation played once',
        ),
      ]);
    });

    test(
      '0.6 and 1.2 s are inside the range of an animation played once',
      () async {
        // They are not a whole number of frames at 12 fps (7.2 and 14.4), so
        // that is the only issue they give.
        final catalog = realCatalog();
        final animations = catalog['animations']! as List;
        (animations[6] as Map)['seconds'] = 0.6;
        (animations[7] as Map)['seconds'] = 1.2;

        expect(await catalogIssues(catalog), [
          inCatalog(
            'animations[6].seconds',
            'must be a whole number of frames at 12 fps',
          ),
          inCatalog(
            'animations[7].seconds',
            'must be a whole number of frames at 12 fps',
          ),
        ]);
      },
    );

    test('seconds that are not a whole number of frames', () async {
      final catalog = realCatalog();
      // 0.7 s at 12 fps are 8.4 frames; 0.67 s are 8.04 (2 decimals).
      ((catalog['animations']! as List)[2] as Map)['seconds'] = 0.7;

      expect(await catalogIssues(catalog), [
        inCatalog(
          'animations[2].seconds',
          'must be a whole number of frames at 12 fps',
        ),
      ]);
    });

    test('a loop that is not true or false, and wrong seconds', () async {
      final catalog = realCatalog();
      final animations = catalog['animations']! as List;
      (animations[0] as Map)['loop'] = 'yes';
      (animations[1] as Map)['seconds'] = 0;

      expect(await catalogIssues(catalog), [
        inCatalog('animations[0].loop', 'must be true or false'),
        inCatalog('animations[1].seconds', 'must be a positive number'),
      ]);
    });

    test('every problem of the catalog comes in one report', () async {
      final catalog = realCatalog()..['fps'] = 0;
      (catalog['silhouettes']! as List).removeLast();
      (catalog['defaultLook']! as Map)['hairstyle'] = 'mohawk';
      ((catalog['skinTones']! as List)[0] as Map)['ramp'] = ['#000000'];

      final issues = await catalogIssues(catalog);

      expect(issues, hasLength(4));
      expect(issues.every((i) => i.startsWith('player_catalog.json')), isTrue);
    });
  });

  group('an index of the art that does not match the catalog', () {
    test('a model that is missing', () async {
      final index = indexFor(realCatalog());
      (index['models']! as Map).remove('player-hair-bun-s2');
      (index['models']! as Map).remove('player-tool-shears');

      expect(await indexIssues(index), [
        inIndex('models.player-hair-bun-s2', 'is required'),
        inIndex('models.player-tool-shears', 'is required'),
      ]);
    });

    test('an animation or a direction that is missing', () async {
      final index = indexFor(realCatalog());
      final models = index['models']! as Map;
      (models['player-body-s1'] as Map).remove('sleep');
      ((models['player-outfit-rain-s2'] as Map)['dig'] as Map).remove('ne');
      (models['player-tool-hoe'] as Map).remove('dig');

      expect(await indexIssues(index), [
        inIndex('models.player-body-s1.sleep', 'is required'),
        inIndex('models.player-outfit-rain-s2.dig.ne', 'is required'),
        inIndex('models.player-tool-hoe.dig', 'is required'),
      ]);
    });

    test('frames that do not match the duration of the catalog', () async {
      final index = indexFor(realCatalog());
      final models = index['models']! as Map;
      ((models['player-features-s1'] as Map)['water'] as Map)['s'] = 12;
      ((models['player-tool-sickle'] as Map)['harvest'] as Map)['w'] = 0;

      expect(await indexIssues(index), [
        inIndex(
          'models.player-features-s1.water.s',
          'has 12 frames but the catalog says 14',
        ),
        inIndex(
          'models.player-tool-sickle.harvest.w',
          'must be a whole number above 0',
        ),
      ]);
    });

    test('frames per second that are not the ones of the catalog', () async {
      final index = indexFor(realCatalog())..['fps'] = 24;

      expect(await indexIssues(index), [
        inIndex('fps', 'must be 12, as in the catalog'),
      ]);
    });

    test('models that are not an object', () async {
      expect(await indexIssues({'fps': 12, 'models': <Object?>[]}), [
        inIndex('models', 'must be an object'),
      ]);
    });

    test('a catalog with problems is not checked against the art', () async {
      final catalog = realCatalog();
      (catalog['outfits']! as List).removeLast();

      final issues = issuesOf(await failureOf(catalog, index: {}));

      expect(issues, [
        inCatalog('outfits', 'must have 12 items but has 11'),
      ]);
    });
  });
}
