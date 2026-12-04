import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/services/action_text_catalog.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';

/// Checks that every text of the action button exists in Spanish and English
/// and is from 1 to 14 characters long (the limit of a button), so that a bad
/// text is a configuration error when the map opens and not a cut-off label.
///
/// It checks the key of "use" and the one of every action of the rules, and
/// fails with a [DesignDataFailure] with one issue for each problem.
class ValidateActionTexts implements UseCase<Unit, ActionRules> {
  /// Creates the use case with the `catalog` where the texts are.
  const ValidateActionTexts(this._catalog);

  final ActionTextCatalog _catalog;

  /// The languages of the game.
  static const List<String> languages = ['es', 'en'];

  /// The longest text of a button.
  static const int maxLength = 14;

  static const String _file = 'action_rules.json';

  @override
  Future<Either<Failure, Unit>> call(ActionRules rules) async {
    final keys = <(String path, String key)>[
      ('useAction.textKey', rules.useAction.textKey),
      for (final (i, action) in rules.actions.indexed)
        ('actions[$i].textKey', action.textKey),
    ];
    final issues = <DesignDataIssue>[];
    for (final (path, key) in keys) {
      for (final language in languages) {
        final text = await _catalog.textOf(key: key, languageCode: language);
        final reason = _problemOf(key, language, text);
        if (reason != null) {
          issues.add(DesignDataIssue(file: _file, path: path, reason: reason));
        }
      }
    }
    return issues.isEmpty ? right(unit) : left(DesignDataFailure(issues));
  }

  String? _problemOf(String key, String language, String? text) {
    if (text == null) return 'text "$key" is missing in "$language"';
    final length = text.trim().length;
    if (length == 0) return 'text "$key" is empty in "$language"';
    if (text.length > maxLength) {
      return 'text "$key" in "$language" has ${text.length} characters '
          '(at most $maxLength)';
    }
    return null;
  }
}
