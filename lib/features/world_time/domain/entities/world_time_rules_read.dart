import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// What was read from `world_time.json`: the rules to use and every problem
/// found.
class WorldTimeRulesRead {
  /// Creates the result.
  const WorldTimeRulesRead({required this.rules, required this.issues});

  /// The rules: those of the file, with each wrong part by default.
  final WorldTimeRules rules;

  /// Everything that is wrong in the file, in the order it was found.
  final List<DesignDataIssue> issues;
}
