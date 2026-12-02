import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the native configuration: the game is only shown in landscape.
void main() {
  group('Android', () {
    late String manifest;

    setUpAll(
      () => manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync(),
    );

    test('the main activity is locked to landscape', () {
      final match = RegExp(
        'android:screenOrientation="([^"]+)"',
      ).firstMatch(manifest);

      expect(match, isNotNull, reason: 'no android:screenOrientation');
      expect(
        ['sensorLandscape', 'landscape', 'userLandscape', 'reverseLandscape'],
        contains(match!.group(1)),
      );
    });

    test('no activity declares a portrait orientation', () {
      final values = RegExp(
        'android:screenOrientation="([^"]+)"',
      ).allMatches(manifest).map((m) => m.group(1)!.toLowerCase()).toList();

      expect(values, isNotEmpty);
      expect(values.where((value) => value.contains('portrait')), isEmpty);
    });
  });

  group('iOS', () {
    late String plist;

    setUpAll(
      () => plist = File('ios/Runner/Info.plist').readAsStringSync(),
    );

    List<String> orientations(String key) {
      final match = RegExp(
        '<key>$key</key>\\s*<array>(.*?)</array>',
        dotAll: true,
      ).firstMatch(plist);
      expect(match, isNotNull, reason: 'no $key');
      return RegExp(
        '<string>(.*?)</string>',
      ).allMatches(match!.group(1)!).map((m) => m.group(1)!).toList();
    }

    for (final key in [
      'UISupportedInterfaceOrientations',
      'UISupportedInterfaceOrientations~ipad',
    ]) {
      test('$key has only landscape orientations', () {
        final values = orientations(key);

        expect(
          values.where((value) => value.contains('Portrait')),
          isEmpty,
          reason: 'portrait found in $key',
        );
        expect(
          values,
          containsAll([
            'UIInterfaceOrientationLandscapeLeft',
            'UIInterfaceOrientationLandscapeRight',
          ]),
        );
      });
    }
  });
}
