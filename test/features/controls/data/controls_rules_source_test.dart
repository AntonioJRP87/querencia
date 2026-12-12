import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/data/datasources/controls_rules_source.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';

import '../../../support/fake_asset_bundle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const path = 'assets/data/controls_rules.json';

  const expected = ControlsRules(
    joystickBaseDp: 112,
    joystickThumbDp: 48,
    joystickRestOpacity: 0.4,
    restZoneDp: 128,
    holdMilliseconds: 200,
    tapSlopDp: 8,
    runTiltThreshold: 0.5,
    walkTilesPerSecond: 1.6,
    runTilesPerSecond: 3.5,
    walkTiredTilesPerSecond: 0.96,
    pathCellTiles: 0.5,
    stuckSeconds: 0.5,
    dogMinTiles: 2,
    dogMaxTiles: 3,
    dogTilesPerSecond: 4,
    dogRepathSeconds: 0.5,
  );

  /// The text of the rules with the given [overrides]; a value of `null` (the
  /// Dart one) removes the field.
  String textWith([Map<String, Object?> overrides = const {}]) {
    final values = <String, Object?>{
      'joystickBaseDp': 112,
      'joystickThumbDp': 48,
      'joystickRestOpacity': 0.4,
      'restZoneDp': 128,
      'holdMilliseconds': 200,
      'tapSlopDp': 8,
      'runTiltThreshold': 0.5,
      'walkTilesPerSecond': 1.6,
      'runTilesPerSecond': 3.5,
      'walkTiredTilesPerSecond': 0.96,
      'pathCellTiles': 0.5,
      'stuckSeconds': 0.5,
      'dogMinTiles': 2,
      'dogMaxTiles': 3,
      'dogTilesPerSecond': 4,
      'dogRepathSeconds': 0.5,
      ...overrides,
    }..removeWhere((key, value) => value == null && overrides.containsKey(key));
    final fields = values.entries
        .map((e) => '"${e.key}": ${_json(e.value)}')
        .join(', ');
    return '{$fields}';
  }

  ControlsRulesSource sourceOf(String? text) => ControlsRulesSource(
    bundle: FakeAssetBundle({path: ?text}),
  );

  Future<DesignDataFailure> failureOf(String? text) async {
    final result = await sourceOf(text).load();
    return result.getLeft().toNullable()! as DesignDataFailure;
  }

  List<String> pathsOf(DesignDataFailure failure) =>
      failure.issues.map((i) => '${i.path}: ${i.reason}').toList();

  group('reads the rules', () {
    test('of the file of the game', () async {
      final text = File(path).readAsStringSync();

      final result = await sourceOf(text).load();

      expect(result.getRight().toNullable(), expected);
    });

    test('from the bundle it is given, at the path of the rules', () async {
      final bundle = FakeAssetBundle({path: textWith()});

      await ControlsRulesSource(bundle: bundle).load();

      expect(bundle.requested, [path]);
    });

    test('whole numbers where a decimal is allowed', () async {
      final result = await sourceOf(
        textWith({
          'tapSlopDp': 8,
          'walkTilesPerSecond': 1.6,
          'stuckSeconds': 1,
        }),
      ).load();

      expect(result.getRight().toNullable()!.stuckSeconds, 1.0);
    });

    test('a field that it does not know is not a problem here', () async {
      final result = await sourceOf(
        textWith({'extra': true}),
      ).load();

      expect(result.isRight(), isTrue);
    });
  });

  group('rules that cannot be read', () {
    test('a file that is missing', () async {
      final failure = await failureOf(null);

      expect(failure.issues, hasLength(1));
      expect(failure.issues.single.file, 'controls_rules.json');
      expect(failure.issues.single.path, '');
      expect(failure.issues.single.reason, startsWith('cannot be read'));
    });

    test('JSON that is not valid', () async {
      final failure = await failureOf('{ "joystickBaseDp": ');

      expect(failure.issues.single.file, 'controls_rules.json');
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
    test(
      'an empty object lacks all of them, in the order of the file',
      () async {
        final failure = await failureOf('{}');

        expect(pathsOf(failure), [
          'joystickBaseDp: is required',
          'joystickThumbDp: is required',
          'joystickRestOpacity: is required',
          'restZoneDp: is required',
          'holdMilliseconds: is required',
          'tapSlopDp: is required',
          'runTiltThreshold: is required',
          'walkTilesPerSecond: is required',
          'runTilesPerSecond: is required',
          'walkTiredTilesPerSecond: is required',
          'pathCellTiles: is required',
          'stuckSeconds: is required',
          'dogMinTiles: is required',
          'dogMaxTiles: is required',
          'dogTilesPerSecond: is required',
          'dogRepathSeconds: is required',
        ]);
      },
    );

    test('one that is missing', () async {
      final failure = await failureOf(textWith({'tapSlopDp': null}));

      expect(pathsOf(failure), ['tapSlopDp: is required']);
    });

    test('the time to hold that is not a positive whole number', () async {
      for (final value in [0, -200, 0.5, '"long"']) {
        final failure = await failureOf(textWith({'holdMilliseconds': value}));

        expect(
          pathsOf(failure),
          ['holdMilliseconds: must be a positive integer'],
          reason: '$value',
        );
      }
    });

    test('a measure that is not a positive number', () async {
      for (final key in [
        'joystickBaseDp',
        'joystickThumbDp',
        'restZoneDp',
        'tapSlopDp',
        'walkTilesPerSecond',
        'walkTiredTilesPerSecond',
        'pathCellTiles',
        'stuckSeconds',
        'dogMinTiles',
        'dogTilesPerSecond',
        'dogRepathSeconds',
      ]) {
        for (final value in [0, -1, '"wide"']) {
          final failure = await failureOf(textWith({key: value}));

          expect(
            pathsOf(failure).first,
            '$key: must be a positive number',
            reason: '$key = $value',
          );
        }
      }
    });

    test('an opacity or a threshold outside 0 to 1', () async {
      for (final key in ['joystickRestOpacity', 'runTiltThreshold']) {
        for (final value in [0, -0.1, 1.5, '"half"']) {
          final failure = await failureOf(textWith({key: value}));

          expect(
            pathsOf(failure),
            ['$key: must be a number above 0 and up to 1'],
            reason: '$key = $value',
          );
        }
      }
    });

    test('a threshold of exactly 1 is allowed', () async {
      final result = await sourceOf(textWith({'runTiltThreshold': 1})).load();

      expect(result.getRight().toNullable()!.runTiltThreshold, 1.0);
    });

    test('a base that is not bigger than the thumb', () async {
      final failure = await failureOf(
        textWith({'joystickBaseDp': 48, 'joystickThumbDp': 48}),
      );

      expect(
        pathsOf(failure),
        ['joystickBaseDp: must be bigger than joystickThumbDp'],
      );
    });

    test('running that is not faster than walking', () async {
      final failure = await failureOf(
        textWith({'walkTilesPerSecond': 5, 'runTilesPerSecond': 5}),
      );

      expect(
        pathsOf(failure),
        ['runTilesPerSecond: must be faster than walkTilesPerSecond'],
      );
    });

    test('walking without energy that is faster than walking', () async {
      final failure = await failureOf(
        textWith({'walkTilesPerSecond': 1.6, 'walkTiredTilesPerSecond': 1.7}),
      );

      expect(
        pathsOf(failure),
        ['walkTiredTilesPerSecond: must not be faster than walkTilesPerSecond'],
      );
    });

    test('walking without energy as fast as walking is allowed', () async {
      final result = await sourceOf(
        textWith({'walkTilesPerSecond': 1.6, 'walkTiredTilesPerSecond': 1.6}),
      ).load();

      expect(result.getRight().toNullable()!.walkTiredTilesPerSecond, 1.6);
    });

    test('a furthest distance that is not bigger than the nearest', () async {
      final failure = await failureOf(
        textWith({'dogMinTiles': 3, 'dogMaxTiles': 2}),
      );

      expect(
        pathsOf(failure),
        ['dogMaxTiles: must be bigger than dogMinTiles'],
      );
    });

    test(
      'a comparison is not made with a value that is already wrong',
      () async {
        final failure = await failureOf(textWith({'joystickThumbDp': 'big'}));

        expect(pathsOf(failure), [
          'joystickThumbDp: must be a positive number',
        ]);
      },
    );

    test('every wrong value is reported, with the name of the file', () async {
      final failure = await failureOf(
        textWith({
          'holdMilliseconds': 0,
          'tapSlopDp': 0,
          'joystickRestOpacity': 2,
          'dogRepathSeconds': -1,
        }),
      );

      expect(failure.issues, hasLength(4));
      expect(failure.issues.map((i) => i.file).toSet(), {
        'controls_rules.json',
      });
    });
  });
}

String _json(Object? value) => value is String && value.startsWith('"')
    ? value
    : value is String
    ? '"$value"'
    : '$value';
