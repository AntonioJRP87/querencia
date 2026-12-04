import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/camera/data/datasources/camera_rules_source.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';

import '../../../support/fake_asset_bundle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const path = 'assets/data/camera_rules.json';

  const expected = CameraRules(
    zoom: 1,
    settleSeconds: 0.3,
    centralZoneFraction: 0.5,
    snapDp: 0.5,
    followerWeight: 0.25,
  );

  String textWith([Map<String, Object?> overrides = const {}]) {
    final values = <String, Object?>{
      'zoom': 1,
      'settleSeconds': 0.3,
      'centralZoneFraction': 0.5,
      'snapDp': 0.5,
      'followerWeight': 0.25,
      ...overrides,
    }..removeWhere((key, value) => value == null && overrides.containsKey(key));
    final fields = values.entries
        .map((e) => '"${e.key}": ${e.value}')
        .join(', ');
    return '{$fields}';
  }

  CameraRulesSource sourceOf(String? text) => CameraRulesSource(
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

      await CameraRulesSource(bundle: bundle).load();

      expect(bundle.requested, [path]);
    });

    test('a weight of 0 (only the player) and of 1 (only the dog)', () async {
      for (final weight in [0, 1]) {
        final result = await sourceOf(
          textWith({'followerWeight': weight}),
        ).load();

        expect(
          result.getRight().toNullable()!.followerWeight,
          weight.toDouble(),
        );
      }
    });

    test('a field that it does not know is not a problem here', () async {
      final result = await sourceOf(textWith({'extra': true})).load();

      expect(result.isRight(), isTrue);
    });
  });

  group('rules that cannot be read', () {
    test('a file that is missing', () async {
      final failure = await failureOf(null);

      expect(failure.issues.single.file, 'camera_rules.json');
      expect(failure.issues.single.path, '');
      expect(failure.issues.single.reason, startsWith('cannot be read'));
    });

    test('JSON that is not valid', () async {
      final failure = await failureOf('{ "zoom": ');

      expect(failure.issues.single.reason, startsWith('is not valid JSON'));
    });

    test('JSON that is not an object', () async {
      final failure = await failureOf('[1]');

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
          'zoom: is required',
          'settleSeconds: is required',
          'centralZoneFraction: is required',
          'snapDp: is required',
          'followerWeight: is required',
        ]);
      },
    );

    test('one that is missing', () async {
      final failure = await failureOf(textWith({'snapDp': null}));

      expect(pathsOf(failure), ['snapDp: is required']);
    });

    test('a measure that is not a positive number', () async {
      for (final key in ['zoom', 'settleSeconds', 'snapDp']) {
        for (final value in [0, -1, '"far"']) {
          final failure = await failureOf(textWith({key: value}));

          expect(
            pathsOf(failure),
            ['$key: must be a positive number'],
            reason: '$key = $value',
          );
        }
      }
    });

    test('a central zone outside 0 to 1', () async {
      for (final value in [0, -0.5, 1.2, '"half"']) {
        final failure = await failureOf(
          textWith({'centralZoneFraction': value}),
        );

        expect(
          pathsOf(failure),
          ['centralZoneFraction: must be a number above 0 and up to 1'],
          reason: '$value',
        );
      }
    });

    test('a weight outside 0 to 1', () async {
      for (final value in [-0.1, 1.1, '"heavy"']) {
        final failure = await failureOf(textWith({'followerWeight': value}));

        expect(
          pathsOf(failure),
          ['followerWeight: must be a number from 0 to 1'],
          reason: '$value',
        );
      }
    });

    test('every wrong value is reported, with the name of the file', () async {
      final failure = await failureOf(
        textWith({'zoom': 0, 'snapDp': 0, 'followerWeight': 2}),
      );

      expect(failure.issues, hasLength(3));
      expect(failure.issues.map((i) => i.file).toSet(), {'camera_rules.json'});
    });
  });
}
