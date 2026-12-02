import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('project setup', () {
    late String pubspec;
    late String dependencies;
    late String devDependencies;

    setUpAll(() {
      pubspec = File('pubspec.yaml').readAsStringSync();
      final devIndex = pubspec.indexOf('\ndev_dependencies:');
      final flutterIndex = pubspec.indexOf('\nflutter:');
      dependencies = pubspec.substring(0, devIndex);
      devDependencies = pubspec.substring(devIndex, flutterIndex);
    });

    bool declares(String section, String name) =>
        RegExp('^  $name:', multiLine: true).hasMatch(section);

    test('declares the approved runtime dependencies', () {
      for (final name in [
        'flutter_bloc',
        'equatable',
        'get_it',
        'go_router',
        'fpdart',
        'intl',
        'flutter_localizations',
      ]) {
        expect(declares(dependencies, name), isTrue, reason: name);
      }
    });

    test('declares the approved dev dependencies', () {
      for (final name in ['very_good_analysis', 'bloc_test', 'mocktail']) {
        expect(declares(devDependencies, name), isTrue, reason: name);
      }
    });

    test('replaces flutter_lints with very_good_analysis', () {
      expect(declares(devDependencies, 'flutter_lints'), isFalse);

      final options = File('analysis_options.yaml').readAsStringSync();
      expect(
        options,
        contains('include: package:very_good_analysis/analysis_options.yaml'),
      );
      expect(options, isNot(contains('flutter_lints')));
    });
  });
}
