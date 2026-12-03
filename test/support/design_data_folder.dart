import 'dart:convert';
import 'dart:io';

import 'package:querencia/features/design_data/domain/validation/schema_validator.dart';

/// Checks a folder of design data (`*.json`) and its `schemas/` subfolder.
///
/// Returns one line per problem, empty if everything is fine:
/// - a data file without schema, or a schema without data file,
/// - a file that is not valid JSON,
/// - every way a data file does not follow its schema (file · field ·
///   reason).
List<String> checkDesignDataFolder(Directory data) {
  final problems = <String>[];
  final schemas = Directory('${data.path}/schemas');

  final dataFiles = _names(data, '.json');
  final schemaFiles = schemas.existsSync()
      ? _names(schemas, '.schema.json')
      : <String>{};

  for (final name in dataFiles.difference(schemaFiles)) {
    problems.add('$name.json: there is no schemas/$name.schema.json');
  }
  for (final name in schemaFiles.difference(dataFiles)) {
    problems.add('schemas/$name.schema.json: there is no $name.json');
  }

  const validator = SchemaValidator();
  for (final name in dataFiles.intersection(schemaFiles)) {
    final document = _read('${data.path}/$name.json', '$name.json', problems);
    final schema = _read(
      '${schemas.path}/$name.schema.json',
      'schemas/$name.schema.json',
      problems,
    );
    if (document == null || schema is! Map<String, Object?>) continue;
    for (final issue in validator.validate(
      file: '$name.json',
      document: document,
      schema: schema,
    )) {
      problems.add(issue.toString());
    }
  }
  problems.sort();
  return problems;
}

/// Names (without [suffix]) of the files in [folder] that end with it.
Set<String> _names(Directory folder, String suffix) => folder
    .listSync()
    .whereType<File>()
    .map((f) => f.uri.pathSegments.last)
    .where((n) => n.endsWith(suffix) && !n.startsWith('.'))
    .where((n) => suffix != '.json' || !n.endsWith('.schema.json'))
    .map((n) => n.substring(0, n.length - suffix.length))
    .toSet();

Object? _read(String path, String label, List<String> problems) {
  try {
    return jsonDecode(File(path).readAsStringSync());
  } on FormatException catch (e) {
    problems.add('$label · (document) · is not valid JSON: ${e.message}');
    return null;
  }
}
