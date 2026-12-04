import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/services/action_text_catalog.dart';
import 'package:querencia/features/controls/domain/usecases/validate_action_texts.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';

class _MockCatalog extends Mock implements ActionTextCatalog {}

void main() {
  const rules = ActionRules(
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
    ],
  );

  late _MockCatalog catalog;
  late ValidateActionTexts useCase;

  setUp(() {
    catalog = _MockCatalog();
    useCase = ValidateActionTexts(catalog);
  });

  /// Answers [text] for [key] in [language]; a short good text for the rest.
  void answer(String key, String language, String? text) {
    when(
      () => catalog.textOf(key: key, languageCode: language),
    ).thenAnswer((_) async => text);
  }

  void allGood() {
    when(
      () => catalog.textOf(
        key: any(named: 'key'),
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer((_) async => 'Texto');
  }

  Future<List<String>> issuesOf(ActionRules r) async {
    final result = await useCase(r);
    return result.match(
      (f) => (f as DesignDataFailure).issues.map((i) => '$i').toList(),
      (_) => <String>[],
    );
  }

  test('success: every key exists in es and en and fits', () async {
    allGood();
    expect((await useCase(rules)).isRight(), isTrue);
    for (final key in ['actionUse', 'actionEnter', 'actionPickUp']) {
      for (final language in ['es', 'en']) {
        verify(
          () => catalog.textOf(key: key, languageCode: language),
        ).called(1);
      }
    }
  });

  test('empty: no actions only checks "use"', () async {
    allGood();
    final result = await useCase(rules.copyWith(actions: const []));
    expect(result.isRight(), isTrue);
    verify(
      () => catalog.textOf(key: 'actionUse', languageCode: 'es'),
    ).called(1);
    verifyNever(
      () => catalog.textOf(
        key: 'actionEnter',
        languageCode: any(named: 'languageCode'),
      ),
    );
  });

  test('exactly 14 characters is valid, 1 too', () async {
    allGood();
    answer('actionEnter', 'es', 'a' * 14);
    answer('actionEnter', 'en', 'a');
    expect(await issuesOf(rules), isEmpty);
  });

  test('a key that is missing in es is reported with its language', () async {
    allGood();
    answer('actionPickUp', 'es', null);
    final issues = await issuesOf(rules);
    expect(issues, hasLength(1));
    expect(issues.single, allOf(contains('actionPickUp'), contains('es')));
  });

  test('a key that is missing in en is reported', () async {
    allGood();
    answer('actionEnter', 'en', null);
    final issues = await issuesOf(rules);
    expect(issues, hasLength(1));
    expect(issues.single, allOf(contains('actionEnter'), contains('en')));
  });

  test('an empty text is reported', () async {
    allGood();
    answer('actionUse', 'en', '');
    expect(await issuesOf(rules), hasLength(1));
  });

  test('a text of 15 characters is reported', () async {
    allGood();
    answer('actionUse', 'es', 'a' * 15);
    final issues = await issuesOf(rules);
    expect(issues, hasLength(1));
    expect(issues.single, contains('15'));
  });

  test('a text of only spaces is empty', () async {
    allGood();
    answer('actionUse', 'es', '   ');
    expect(await issuesOf(rules), hasLength(1));
  });

  test('every problem comes together, one issue each', () async {
    allGood();
    answer('actionUse', 'es', null);
    answer('actionEnter', 'es', 'a' * 20);
    answer('actionPickUp', 'en', '');
    expect(await issuesOf(rules), hasLength(3));
  });

  test('the issue names the file of the rules', () async {
    allGood();
    answer('actionUse', 'es', null);
    expect((await issuesOf(rules)).single, contains('action_rules.json'));
  });
}
