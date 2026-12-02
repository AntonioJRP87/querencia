import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the iOS build configuration: minimum version and the values that
/// differ between the dev and prod flavors.
void main() {
  test('every build configuration requires iOS 15', () {
    final project = File(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).readAsStringSync();

    final targets = RegExp(
      'IPHONEOS_DEPLOYMENT_TARGET = ([^;]+);',
    ).allMatches(project).map((m) => m.group(1)).toList();

    expect(targets, isNotEmpty);
    expect(targets.toSet(), {'15.0'}, reason: 'found $targets');
  });

  group('flavor settings', () {
    String setting(String file, String name) {
      final content = File('ios/Flutter/$file').readAsStringSync();
      final match = RegExp(
        '^$name\\s*=\\s*(.+)\$',
        multiLine: true,
      ).firstMatch(content);
      expect(match, isNotNull, reason: '$name missing in $file');
      return match!.group(1)!.trim();
    }

    test('dev installs as com.antoniojrp.querencia.dev', () {
      expect(
        setting('dev.xcconfig', 'APP_BUNDLE_ID'),
        'com.antoniojrp.querencia.dev',
      );
      expect(setting('dev.xcconfig', 'APP_DISPLAY_NAME'), 'Querencia Dev');
    });

    test('prod keeps com.antoniojrp.querencia', () {
      expect(
        setting('prod.xcconfig', 'APP_BUNDLE_ID'),
        'com.antoniojrp.querencia',
      );
      expect(setting('prod.xcconfig', 'APP_DISPLAY_NAME'), 'Querencia');
    });
  });
}
