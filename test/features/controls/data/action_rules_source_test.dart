import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/data/datasources/action_rules_source.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';

import '../../../support/fake_asset_bundle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const path = 'assets/data/action_rules.json';

  const expected = ActionRules(
    reachTiles: 1.5,
    animalReachTiles: 2,
    coneDegrees: 90,
    switchMarginTiles: 0.25,
    tieTiles: 0.05,
    minSwitchMilliseconds: 150,
    footprintRadiusTiles: 0.5,
    facingMinTilt: 0.1,
    holeDp: 96,
    buttonDp: 88,
    pressMilliseconds: 80,
    blinkMilliseconds: 150,
    contourDp: 2,
    idleOpacity: 0.5,
    useAction: ActionLabel(id: 'use', textKey: 'actionUse'),
    actions: [
      ActionDefinition(
        objectName: 'casa',
        id: 'enter',
        textKey: 'actionEnter',
        reach: ActionReach.object,
      ),
      ActionDefinition(
        objectName: 'seta',
        id: 'pickUp',
        textKey: 'actionPickUp',
        reach: ActionReach.object,
      ),
      ActionDefinition(
        objectName: 'perro',
        id: 'pet',
        textKey: 'actionPet',
        reach: ActionReach.animal,
      ),
    ],
  );

  Map<String, Object?> action(Map<String, Object?> overrides) => {
    'objectName': 'casa',
    'id': 'enter',
    'textKey': 'actionEnter',
    'reach': 'object',
    ...overrides,
  }..removeWhere((key, value) => value == null && overrides.containsKey(key));

  /// The text of the rules with the given [overrides]; a Dart `null` removes
  /// the field.
  String textWith([Map<String, Object?> overrides = const {}]) {
    final values = <String, Object?>{
      'reachTiles': 1.5,
      'animalReachTiles': 2,
      'coneDegrees': 90,
      'switchMarginTiles': 0.25,
      'tieTiles': 0.05,
      'minSwitchMilliseconds': 150,
      'footprintRadiusTiles': 0.5,
      'facingMinTilt': 0.1,
      'holeDp': 96,
      'buttonDp': 88,
      'pressMilliseconds': 80,
      'blinkMilliseconds': 150,
      'contourDp': 2,
      'idleOpacity': 0.5,
      'useAction': {'id': 'use', 'textKey': 'actionUse'},
      'actions': [action({})],
      ...overrides,
    }..removeWhere((key, value) => value == null && overrides.containsKey(key));
    return jsonEncode(values);
  }

  ActionRulesSource sourceOf(String? text) =>
      ActionRulesSource(bundle: FakeAssetBundle({path: ?text}));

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

      await ActionRulesSource(bundle: bundle).load();

      expect(bundle.requested, [path]);
    });

    test('with no actions at all (an empty list is valid)', () async {
      final result = await sourceOf(textWith({'actions': <Object?>[]})).load();

      expect(result.getRight().toNullable()!.actions, isEmpty);
    });

    test('whole numbers where a decimal is allowed', () async {
      final result = await sourceOf(
        textWith({'reachTiles': 2, 'tieTiles': 0}),
      ).load();

      final rules = result.getRight().toNullable()!;
      expect(rules.reachTiles, 2.0);
      expect(rules.tieTiles, 0.0);
    });

    test('a margin, an interval and a tilt of 0 and a tilt of 1', () async {
      final result = await sourceOf(
        textWith({
          'switchMarginTiles': 0,
          'minSwitchMilliseconds': 0,
          'facingMinTilt': 1,
        }),
      ).load();

      expect(result.isRight(), isTrue);
    });

    test('the action of an object by its name, and its reach', () async {
      expect(expected.actionFor('seta')!.id, 'pickUp');
      expect(expected.actionFor('arbol'), isNull);
      expect(expected.reachFor(ActionReach.object), 1.5);
      expect(expected.reachFor(ActionReach.animal), 2);
    });
  });

  group('rules that cannot be read', () {
    test('a file that is missing', () async {
      final failure = await failureOf(null);

      expect(failure.issues, hasLength(1));
      expect(failure.issues.single.file, 'action_rules.json');
      expect(failure.issues.single.path, '');
      expect(failure.issues.single.reason, startsWith('cannot be read'));
    });

    test('JSON that is not valid', () async {
      final failure = await failureOf('{ "reachTiles": ');

      expect(failure.issues.single.reason, startsWith('is not valid JSON'));
    });

    test('JSON that is not an object', () async {
      final failure = await failureOf('[1, 2]');

      expect(pathsOf(failure), [': must be a JSON object']);
    });
  });

  group('values that are missing or wrong', () {
    test(
      'an empty object lacks all of them, in the order of the file',
      () async {
        final failure = await failureOf('{}');

        expect(pathsOf(failure), [
          'reachTiles: is required',
          'animalReachTiles: is required',
          'coneDegrees: is required',
          'switchMarginTiles: is required',
          'tieTiles: is required',
          'minSwitchMilliseconds: is required',
          'footprintRadiusTiles: is required',
          'facingMinTilt: is required',
          'holeDp: is required',
          'buttonDp: is required',
          'pressMilliseconds: is required',
          'blinkMilliseconds: is required',
          'contourDp: is required',
          'idleOpacity: is required',
          'useAction: is required',
          'actions: is required',
        ]);
      },
    );

    test('a reach, a size or a radius that is not a positive number', () async {
      for (final key in [
        'reachTiles',
        'animalReachTiles',
        'footprintRadiusTiles',
        'holeDp',
        'buttonDp',
        'contourDp',
      ]) {
        for (final value in [0, -1, '"far"']) {
          final failure = await failureOf(textWith({key: value}));

          expect(
            pathsOf(failure).first,
            '$key: must be a positive number',
            reason: '$key = $value',
          );
        }
      }
    });

    test('a cone outside 1 to 360 degrees', () async {
      for (final value in [0, 0.5, -90, 361, '"wide"']) {
        final failure = await failureOf(textWith({'coneDegrees': value}));

        expect(
          pathsOf(failure),
          ['coneDegrees: must be a number from 1 to 360'],
          reason: '$value',
        );
      }
    });

    test('a cone of 1 and of 360 degrees is allowed', () async {
      for (final value in [1, 360]) {
        final result = await sourceOf(textWith({'coneDegrees': value})).load();

        expect(result.isRight(), isTrue, reason: '$value');
      }
    });

    test('a margin or a tie below 0', () async {
      for (final key in ['switchMarginTiles', 'tieTiles']) {
        for (final value in [-0.01, '"some"']) {
          final failure = await failureOf(textWith({key: value}));

          expect(
            pathsOf(failure),
            ['$key: must be a number of 0 or more'],
            reason: '$key = $value',
          );
        }
      }
    });

    test('an interval that is not a whole number of 0 or more', () async {
      for (final value in [-1, 0.5, '"slow"']) {
        final failure = await failureOf(
          textWith({'minSwitchMilliseconds': value}),
        );

        expect(
          pathsOf(failure),
          ['minSwitchMilliseconds: must be a whole number of 0 or more'],
          reason: '$value',
        );
      }
    });

    test('a press or a blink that is not a positive whole number', () async {
      for (final key in ['pressMilliseconds', 'blinkMilliseconds']) {
        for (final value in [0, -80, 0.5]) {
          final failure = await failureOf(textWith({key: value}));

          expect(
            pathsOf(failure),
            ['$key: must be a positive integer'],
            reason: '$key = $value',
          );
        }
      }
    });

    test('a tilt outside 0 to 1 and an opacity outside above 0 to 1', () async {
      for (final value in [-0.1, 1.5]) {
        expect(
          pathsOf(await failureOf(textWith({'facingMinTilt': value}))),
          ['facingMinTilt: must be a number from 0 to 1'],
          reason: '$value',
        );
      }
      for (final value in [0, 1.5]) {
        expect(
          pathsOf(await failureOf(textWith({'idleOpacity': value}))),
          ['idleOpacity: must be a number above 0 and up to 1'],
          reason: '$value',
        );
      }
    });

    test('a hole that is smaller than the button', () async {
      final failure = await failureOf(
        textWith({'holeDp': 80, 'buttonDp': 88}),
      );

      expect(
        pathsOf(failure),
        ['holeDp: must not be smaller than buttonDp'],
      );
    });

    test('a hole as big as the button is allowed', () async {
      final result = await sourceOf(
        textWith({'holeDp': 88, 'buttonDp': 88}),
      ).load();

      expect(result.isRight(), isTrue);
    });

    test(
      'a comparison is not made with a value that is already wrong',
      () async {
        final failure = await failureOf(textWith({'holeDp': 0}));

        expect(pathsOf(failure), ['holeDp: must be a positive number']);
      },
    );

    test('all the problems together, not only the first', () async {
      final failure = await failureOf(
        textWith({'reachTiles': 0, 'coneDegrees': 400, 'tieTiles': -1}),
      );

      expect(pathsOf(failure), [
        'reachTiles: must be a positive number',
        'coneDegrees: must be a number from 1 to 360',
        'tieTiles: must be a number of 0 or more',
      ]);
    });
  });

  group('the actions', () {
    test('a use action that is not an object, or has no id or text', () async {
      expect(
        pathsOf(await failureOf(textWith({'useAction': 3}))),
        ['useAction: must be an object'],
      );
      expect(
        pathsOf(
          await failureOf(
            textWith({
              'useAction': {'id': '', 'textKey': ' '},
            }),
          ),
        ),
        [
          'useAction.id: must be a non-empty text',
          'useAction.textKey: must be a non-empty text',
        ],
      );
      expect(
        pathsOf(
          await failureOf(
            textWith({
              'useAction': <String, Object?>{},
            }),
          ),
        ),
        ['useAction.id: is required', 'useAction.textKey: is required'],
      );
    });

    test('a list of actions that is not a list or has a wrong item', () async {
      expect(
        pathsOf(await failureOf(textWith({'actions': 'house'}))),
        ['actions: must be a list'],
      );
      expect(
        pathsOf(
          await failureOf(
            textWith({
              'actions': [3],
            }),
          ),
        ),
        ['actions[0]: must be an object'],
      );
    });

    test('an action with no name, id or text, or with a wrong reach', () async {
      final failure = await failureOf(
        textWith({
          'actions': [
            action({'objectName': '', 'id': null, 'textKey': ' '}),
            action({'objectName': 'seta', 'reach': 'far'}),
          ],
        }),
      );

      expect(pathsOf(failure), [
        'actions[0].objectName: must be a non-empty text',
        'actions[0].id: is required',
        'actions[0].textKey: must be a non-empty text',
        'actions[1].reach: must be "object" or "animal"',
      ]);
    });

    test('two actions for the same object', () async {
      final failure = await failureOf(
        textWith({
          'actions': [
            action({}),
            action({'id': 'other'}),
          ],
        }),
      );

      expect(pathsOf(failure), ['actions[1].objectName: is repeated']);
    });
  });
}
