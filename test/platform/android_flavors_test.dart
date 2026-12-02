import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the Android build configuration: minimum version and the dev and
/// prod flavors that can be installed side by side.
void main() {
  late String gradle;
  late String manifest;

  setUpAll(() {
    gradle = File('android/app/build.gradle.kts').readAsStringSync();
    manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
  });

  /// The text between the braces that follow [header], found by matching
  /// braces, so the indentation of the file does not matter.
  String blockOf(String source, String header) {
    final start = source.indexOf(header);
    expect(start, isNonNegative, reason: '"$header" not found');
    final open = source.indexOf('{', start);
    var depth = 0;
    for (var i = open; i < source.length; i++) {
      if (source[i] == '{') depth++;
      if (source[i] == '}') {
        depth--;
        if (depth == 0) return source.substring(open + 1, i);
      }
    }
    fail('unbalanced braces after "$header"');
  }

  test('requires Android 8 (API 26) or newer', () {
    final defaults = blockOf(gradle, 'defaultConfig');

    expect(RegExp(r'minSdk\s*=\s*26\b').hasMatch(defaults), isTrue);
  });

  test('keeps the production application id as the base id', () {
    final defaults = blockOf(gradle, 'defaultConfig');

    expect(
      RegExp(
        r'applicationId\s*=\s*"com\.antoniojrp\.querencia"',
      ).hasMatch(defaults),
      isTrue,
    );
  });

  group('flavors', () {
    late String flavors;

    setUp(() => flavors = blockOf(gradle, 'productFlavors'));

    test('are exactly dev and prod', () {
      final names = RegExp(
        r'create\("(\w+)"\)',
      ).allMatches(flavors).map((m) => m.group(1)).toList();

      expect(names, ['dev', 'prod']);
    });

    test('share one dimension', () {
      expect(gradle, contains('flavorDimensions'));
      for (final name in ['dev', 'prod']) {
        final block = blockOf(flavors, 'create("$name")');
        expect(RegExp(r'dimension\s*=\s*"env"').hasMatch(block), isTrue);
      }
    });

    test('dev has its own id suffix and launcher name', () {
      final dev = blockOf(flavors, 'create("dev")');

      expect(
        RegExp(r'applicationIdSuffix\s*=\s*"\.dev"').hasMatch(dev),
        isTrue,
      );
      expect(
        RegExp(
          r'manifestPlaceholders\["appName"\]\s*=\s*"Querencia Dev"',
        ).hasMatch(dev),
        isTrue,
      );
    });

    test('prod keeps the base id and has the plain launcher name', () {
      final prod = blockOf(flavors, 'create("prod")');

      expect(prod, isNot(contains('applicationIdSuffix')));
      expect(
        RegExp(
          r'manifestPlaceholders\["appName"\]\s*=\s*"Querencia"',
        ).hasMatch(prod),
        isTrue,
      );
    });
  });

  test('the launcher name comes from the flavor placeholder', () {
    expect(manifest, contains(r'android:label="${appName}"'));
  });
}
