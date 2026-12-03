import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';

/// One or more design data files do not follow their schema.
class DesignDataFailure extends Failure {
  /// Creates a failure with every [issues] found.
  const DesignDataFailure(this.issues)
    : super('Design data does not follow its schema');

  /// Everything that is wrong, in the order the files were checked.
  final List<DesignDataIssue> issues;

  @override
  String get message =>
      '${super.message}: ${issues.length} issue(s)\n${issues.join('\n')}';

  @override
  List<Object?> get props => [issues];
}
