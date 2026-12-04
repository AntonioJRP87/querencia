import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/usecases/validate_action_texts.dart';
import 'package:querencia/features/controls/presentation/l10n_action_text_catalog.dart';

import '../../../support/controls_files_check.dart';

void main() {
  const catalog = L10nActionTextCatalog();

  test('gives the text of a key in each language', () async {
    expect(await catalog.textOf(key: 'actionUse', languageCode: 'es'), 'Usar');
    expect(await catalog.textOf(key: 'actionUse', languageCode: 'en'), 'Use');
    expect(
      await catalog.textOf(key: 'actionPickUp', languageCode: 'es'),
      'Recoger',
    );
    expect(
      await catalog.textOf(key: 'actionEnter', languageCode: 'en'),
      'Enter',
    );
    expect(await catalog.textOf(key: 'actionPet', languageCode: 'en'), 'Pet');
  });

  test('an unknown key or language gives null', () async {
    expect(await catalog.textOf(key: 'nope', languageCode: 'es'), isNull);
    expect(await catalog.textOf(key: 'actionUse', languageCode: 'fr'), isNull);
  });

  test('the real rules and the real translations agree', () async {
    final rules = await readActionRules();
    final result = await const ValidateActionTexts(catalog)(rules);
    expect(result.isRight(), isTrue);
  });
}
