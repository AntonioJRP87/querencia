import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/map/data/datasources/map_rules_source.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';

import '../../../support/fake_asset_bundle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const path = 'assets/data/map_rules.json';

  MapRulesSource sourceOf(String? text) => MapRulesSource(
    bundle: FakeAssetBundle({path: ?text}),
  );

  Future<DesignDataFailure> failureOf(String? text) async {
    final result = await sourceOf(text).load();
    return result.getLeft().toNullable()! as DesignDataFailure;
  }

  List<String> pathsOf(DesignDataFailure failure) =>
      failure.issues.map((i) => '${i.path}: ${i.reason}').toList();

  const valid =
      '{"tileWidth": 128, "tileHeight": 64, "renderScale": 2, '
      '"testObjectBaseTiles": 0.5, "cameraMarginTiles": 2, '
      '"cameraMarginVerticalTiles": 2}';

  group('reads the rules', () {
    test('of the file of the game', () async {
      final text = File(path).readAsStringSync();

      final result = await sourceOf(text).load();

      expect(
        result.getRight().toNullable(),
        const MapRules(
          tileWidth: 128,
          tileHeight: 64,
          renderScale: 2,
          testObjectBaseTiles: 0.5,
          cameraMarginTiles: 1,
          cameraMarginVerticalTiles: 1.5,
        ),
      );
    });

    test('from the bundle it is given, at the path of the rules', () async {
      final bundle = FakeAssetBundle({path: valid});

      await MapRulesSource(bundle: bundle).load();

      expect(bundle.requested, [path]);
    });

    test('a base given as a whole number is a base like any other', () async {
      final result = await sourceOf(
        '{"tileWidth": 128, "tileHeight": 64, "renderScale": 2, '
        '"testObjectBaseTiles": 1, "cameraMarginTiles": 2, '
        '"cameraMarginVerticalTiles": 2}',
      ).load();

      expect(result.getRight().toNullable()!.testObjectBaseTiles, 1.0);
    });

    test('a field that it does not know is not a problem here', () async {
      final result = await sourceOf(
        '{"tileWidth": 128, "tileHeight": 64, "renderScale": 2, '
        '"testObjectBaseTiles": 0.5, "cameraMarginTiles": 2, '
        '"cameraMarginVerticalTiles": 2, "extra": true}',
      ).load();

      expect(result.isRight(), isTrue);
    });
  });

  group('rules that cannot be read', () {
    test('a file that is missing', () async {
      final failure = await failureOf(null);

      expect(failure.issues, hasLength(1));
      expect(failure.issues.single.file, 'map_rules.json');
      expect(failure.issues.single.path, '');
      expect(failure.issues.single.reason, startsWith('cannot be read'));
    });

    test('JSON that is not valid', () async {
      final failure = await failureOf('{ "tileWidth": ');

      expect(failure.issues.single.file, 'map_rules.json');
      expect(failure.issues.single.reason, startsWith('is not valid JSON'));
    });

    test('JSON that is not an object', () async {
      final failure = await failureOf('[1, 2, 3]');

      expect(pathsOf(failure), [': must be a JSON object']);
    });

    test('an empty file', () async {
      final failure = await failureOf('');

      expect(failure.issues.single.reason, startsWith('is not valid JSON'));
    });
  });

  group('values that are missing or wrong', () {
    test('an empty object lacks the six of them', () async {
      final failure = await failureOf('{}');

      expect(pathsOf(failure), [
        'tileWidth: is required',
        'tileHeight: is required',
        'renderScale: is required',
        'testObjectBaseTiles: is required',
        'cameraMarginTiles: is required',
        'cameraMarginVerticalTiles: is required',
      ]);
    });

    test('one that is missing', () async {
      final failure = await failureOf(
        '{"tileWidth": 128, "renderScale": 2, "testObjectBaseTiles": 0.5, '
        '"cameraMarginTiles": 2, "cameraMarginVerticalTiles": 2}',
      );

      expect(pathsOf(failure), ['tileHeight: is required']);
    });

    test('a size that is not a whole number', () async {
      final failure = await failureOf(
        '{"tileWidth": "wide", "tileHeight": 64.5, "renderScale": 2, '
        '"testObjectBaseTiles": 0.5, "cameraMarginTiles": 2, '
        '"cameraMarginVerticalTiles": 2}',
      );

      expect(pathsOf(failure), [
        'tileWidth: must be a positive integer',
        'tileHeight: must be a positive integer',
      ]);
    });

    test('a size that is zero or negative', () async {
      final failure = await failureOf(
        '{"tileWidth": 0, "tileHeight": -64, "renderScale": 0, '
        '"testObjectBaseTiles": 0.5, "cameraMarginTiles": 2, '
        '"cameraMarginVerticalTiles": 2}',
      );

      expect(pathsOf(failure), [
        'tileWidth: must be a positive integer',
        'tileHeight: must be a positive integer',
        'renderScale: must be a positive integer',
      ]);
    });

    test('a base that is not a positive number', () async {
      for (final value in ['0', '-0.5', '"half"', 'null']) {
        final failure = await failureOf(
          '{"tileWidth": 128, "tileHeight": 64, "renderScale": 2, '
          '"testObjectBaseTiles": $value, "cameraMarginTiles": 2, '
          '"cameraMarginVerticalTiles": 2}',
        );

        expect(
          pathsOf(failure),
          ['testObjectBaseTiles: must be a positive number'],
          reason: value,
        );
      }
    });

    test('every wrong value is reported, with the name of the file', () async {
      final failure = await failureOf(
        '{"tileWidth": 0, "tileHeight": 0, "renderScale": 0, '
        '"testObjectBaseTiles": 0, "cameraMarginTiles": 2, '
        '"cameraMarginVerticalTiles": 2}',
      );

      expect(failure.issues, hasLength(4));
      expect(failure.issues.map((i) => i.file).toSet(), {'map_rules.json'});
    });

    test('a margin of the camera that is not a positive number', () async {
      for (final value in ['0', '-1', '"wide"', 'null']) {
        final failure = await failureOf(
          '{"tileWidth": 128, "tileHeight": 64, "renderScale": 2, '
          '"testObjectBaseTiles": 0.5, "cameraMarginTiles": $value, '
          '"cameraMarginVerticalTiles": 2}',
        );

        expect(
          pathsOf(failure),
          ['cameraMarginTiles: must be a positive number'],
          reason: value,
        );
      }
    });

    test('a margin of the camera narrower than half a tile', () async {
      // 0.5 tiles of 64 px is 32 px, and half the width of the tile is 64.
      final failure = await failureOf(
        '{"tileWidth": 128, "tileHeight": 64, "renderScale": 2, '
        '"testObjectBaseTiles": 0.5, "cameraMarginTiles": 0.5, '
        '"cameraMarginVerticalTiles": 0.5}',
      );

      expect(
        pathsOf(failure),
        [
          'cameraMarginTiles: must be at least half the width of the tile (tileWidth / 2 = 64 px, and it is 32 px)',
        ],
      );
    });

    test('a margin of exactly half a tile is enough', () async {
      final result = await sourceOf(
        '{"tileWidth": 128, "tileHeight": 64, "renderScale": 2, '
        '"testObjectBaseTiles": 0.5, "cameraMarginTiles": 1, '
        '"cameraMarginVerticalTiles": 1}',
      ).load();

      expect(result.getRight().toNullable()!.cameraMarginTiles, 1.0);
    });

    test(
      'the margin is not compared when the sizes are already wrong',
      () async {
        final failure = await failureOf(
          '{"tileWidth": 0, "tileHeight": 64, "renderScale": 2, '
          '"testObjectBaseTiles": 0.5, "cameraMarginTiles": 0.1, '
          '"cameraMarginVerticalTiles": 0.1}',
        );

        expect(pathsOf(failure), ['tileWidth: must be a positive integer']);
      },
    );
  });
}
