import 'dart:ui';

import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/features/controls/domain/services/action_text_catalog.dart';

/// The texts of the action button, read from the translation files (ARB) of
/// the app without a `BuildContext`.
class L10nActionTextCatalog implements ActionTextCatalog {
  /// Creates the catalog.
  const L10nActionTextCatalog();

  @override
  Future<String?> textOf({
    required String key,
    required String languageCode,
  }) async {
    final supported = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == languageCode,
    );
    if (!supported) return null;
    final l10n = await AppLocalizations.delegate.load(Locale(languageCode));
    return textsOf(l10n)[key];
  }

  /// Every text of the action button, by its key, in the language of [l10n].
  static Map<String, String> textsOf(AppLocalizations l10n) => {
    'actionEnter': l10n.actionEnter,
    'actionPickUp': l10n.actionPickUp,
    'actionPet': l10n.actionPet,
    'actionUse': l10n.actionUse,
  };
}
