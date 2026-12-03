import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';

/// Checks a decoded JSON document against a schema.
///
/// It understands a small part of JSON Schema: `type` (`object`, `array`,
/// `string`, `integer`, `number`, `boolean` and `null`), `required`,
/// `properties`, `items`, `enum`, `minimum`, `maximum` and
/// `additionalProperties` (only `false` forbids unknown fields).
///
/// It never stops at the first problem: it returns every issue it finds, in
/// the order of the document.
class SchemaValidator {
  /// Creates a validator.
  const SchemaValidator();

  /// Returns the issues of [document] (read from [file]) against [schema], or
  /// an empty list if it follows the schema.
  List<DesignDataIssue> validate({
    required String file,
    required Object? document,
    required Map<String, Object?> schema,
  }) {
    final issues = <DesignDataIssue>[];
    _check(file, '', document, schema, issues);
    return issues;
  }

  void _check(
    String file,
    String path,
    Object? value,
    Map<String, Object?> schema,
    List<DesignDataIssue> issues,
  ) {
    void report(String at, String reason) =>
        issues.add(DesignDataIssue(file: file, path: at, reason: reason));

    final type = schema['type'];
    if (type is String && !_isOfType(value, type)) {
      report(path, 'must be of type $type but is ${_typeName(value)}');
      return;
    }

    final allowed = schema['enum'];
    if (allowed is List && !allowed.contains(value)) {
      report(path, 'must be one of [${allowed.join(', ')}] but is $value');
    }

    if (value is num) {
      final minimum = schema['minimum'];
      if (minimum is num && value < minimum) {
        report(path, 'must be at least $minimum but is $value');
      }
      final maximum = schema['maximum'];
      if (maximum is num && value > maximum) {
        report(path, 'must be at most $maximum but is $value');
      }
    }

    if (value is Map) {
      _checkObject(file, path, value, schema, issues);
    } else if (value is List) {
      final itemSchema = schema['items'];
      if (itemSchema is Map<String, Object?>) {
        for (var i = 0; i < value.length; i++) {
          _check(file, '$path[$i]', value[i], itemSchema, issues);
        }
      }
    }
  }

  void _checkObject(
    String file,
    String path,
    Map<Object?, Object?> value,
    Map<String, Object?> schema,
    List<DesignDataIssue> issues,
  ) {
    String child(Object? name) => path.isEmpty ? '$name' : '$path.$name';

    final required = schema['required'];
    if (required is List) {
      for (final name in required) {
        if (!value.containsKey(name)) {
          issues.add(
            DesignDataIssue(
              file: file,
              path: child(name),
              reason: 'is required',
            ),
          );
        }
      }
    }

    final properties = schema['properties'];
    final known = properties is Map ? properties : const <Object?, Object?>{};
    for (final entry in value.entries) {
      final propertySchema = known[entry.key];
      if (propertySchema is Map<String, Object?>) {
        _check(file, child(entry.key), entry.value, propertySchema, issues);
      } else if (schema['additionalProperties'] == false) {
        issues.add(
          DesignDataIssue(
            file: file,
            path: child(entry.key),
            reason: 'is not allowed',
          ),
        );
      }
    }
  }

  bool _isOfType(Object? value, String type) => switch (type) {
    'object' => value is Map,
    'array' => value is List,
    'string' => value is String,
    'integer' => value is int,
    'number' => value is num,
    'boolean' => value is bool,
    'null' => value == null,
    _ => true,
  };

  String _typeName(Object? value) => switch (value) {
    null => 'null',
    Map() => 'object',
    List() => 'array',
    String() => 'string',
    int() => 'integer',
    num() => 'number',
    bool() => 'boolean',
    _ => value.runtimeType.toString(),
  };
}
