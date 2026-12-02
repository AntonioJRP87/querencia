import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('project structure', () {
    test('has the core, features and game areas', () {
      for (final path in [
        'lib/core/app',
        'lib/core/config',
        'lib/core/di',
        'lib/core/errors',
        'lib/core/l10n',
        'lib/core/router',
        'lib/core/ui',
        'lib/features',
        'lib/game',
      ]) {
        expect(Directory(path).existsSync(), isTrue, reason: path);
      }
    });

    test('keeps every area tracked by git even when it has no code yet', () {
      for (final path in [
        'lib/core/app',
        'lib/core/config',
        'lib/core/di',
        'lib/core/errors',
        'lib/core/l10n',
        'lib/core/router',
        'lib/core/ui',
        'lib/features',
        'lib/game',
      ]) {
        final entries = Directory(path).listSync();
        expect(entries, isNotEmpty, reason: '$path has no tracked file');
      }
    });
  });

  group('README', () {
    late String readme;

    setUpAll(() => readme = File('README.md').readAsStringSync());

    test('documents the folder structure', () {
      for (final area in ['lib/core', 'lib/features', 'lib/game']) {
        expect(readme, contains(area), reason: area);
      }
      for (final layer in ['domain', 'data', 'presentation']) {
        expect(readme, contains(layer), reason: layer);
      }
    });

    test('documents the dependency rules between layers', () {
      expect(readme, contains('Reglas de dependencia'));
      for (final rule in [
        'domain',
        'data',
        'presentation',
        'lib/game',
        'core',
      ]) {
        expect(
          RegExp('^- \\*\\*.*$rule.*\\*\\*', multiLine: true).hasMatch(readme),
          isTrue,
          reason: 'no dependency rule for $rule',
        );
      }
    });

    test('documents how to run and how to regenerate l10n', () {
      expect(readme, contains('flutter run --flavor dev -t lib/main_dev.dart'));
      expect(
        readme,
        contains('flutter run --flavor prod -t lib/main_prod.dart'),
      );
      expect(readme, contains('flutter gen-l10n'));
    });
  });
}
