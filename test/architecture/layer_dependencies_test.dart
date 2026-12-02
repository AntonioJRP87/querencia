import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'layer_rules.dart';

List<File> dartFilesUnderLib() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart'))
    .toList();

String relative(File file) => file.path.replaceAll(r'\', '/');

void main() {
  final files = dartFilesUnderLib();

  test('lib/ respects the dependency rules between layers', () {
    final imports = {
      for (final f in files) relative(f): extractImports(f.readAsStringSync()),
    };

    final violations = checkLayerDependencies(imports);

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('lib/ uses neither Cubit nor setState with logic', () {
    final sources = {
      for (final f in files) relative(f): f.readAsStringSync(),
    };

    final violations = checkForbiddenUsages(sources);

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('lib/ reads the time only through the game clock', () {
    final sources = {
      for (final f in files) relative(f): f.readAsStringSync(),
    };

    final violations = checkDateTimeNow(sources);

    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
