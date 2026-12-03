import 'package:freezed_annotation/freezed_annotation.dart';

part 'design_data_issue.freezed.dart';

/// One way in which a design data file does not follow its schema.
///
/// [file] is the data file (for example `animals.json`), [path] the field
/// inside it (for example `items[0].price`, empty for the whole document) and
/// [reason] what is wrong with it, for developers and logs.
@freezed
abstract class DesignDataIssue with _$DesignDataIssue {
  /// Creates an issue.
  const factory DesignDataIssue({
    required String file,
    required String path,
    required String reason,
  }) = _DesignDataIssue;

  const DesignDataIssue._();

  @override
  String toString() =>
      '$file · ${path.isEmpty ? '(document)' : path} · $reason';
}
