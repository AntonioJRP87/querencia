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

  String flavor(String name) {
    final match = RegExp(
      'create\\("$name"\\)\\s*\\{(.*?)\\n\\s{8}\\}',
      dotAll: true,
    ).firstMatch(gradle);
    expect(match, isNotNull, reason: 'no "$name" product flavor');
    return match!.group(1)!;
  }

  test('requires Android 8 (API 26) or newer', () {
    expect(gradle, contains('minSdk = 26'));
  });

  test('keeps the production application id as the base id', () {
    expect(gradle, contains('applicationId = "com.antoniojrp.querencia"'));
  });

  test('declares a flavor dimension', () {
    expect(gradle, contains('flavorDimensions'));
  });

  test('dev has its own id suffix and launcher name', () {
    final dev = flavor('dev');

    expect(dev, contains('applicationIdSuffix = ".dev"'));
    expect(dev, contains('"Querencia Dev"'));
  });

  test('prod keeps the base id and has the plain launcher name', () {
    final prod = flavor('prod');

    expect(prod, isNot(contains('applicationIdSuffix')));
    expect(prod, contains('"Querencia"'));
  });

  test('the launcher name comes from the flavor', () {
    expect(manifest, contains(r'android:label="${appName}"'));
  });
}
