import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks that CocoaPods knows the iOS flavors: the native plugins of the
/// project (Drift, path_provider) need a Podfile, and every build
/// configuration `Mode-flavor` must be mapped to a CocoaPods mode and include
/// its own Pods xcconfig.
void main() {
  const flavors = ['dev', 'prod'];
  const modes = ['Debug', 'Release', 'Profile'];

  const podsInclude = '#include? "Pods/Target Support Files/Pods-Runner';

  late String podfile;

  setUpAll(() => podfile = File('ios/Podfile').readAsStringSync());

  /// The Podfile without comment lines.
  String code() => podfile
      .split('\n')
      .where((line) => !line.trimLeft().startsWith('#'))
      .join('\n');

  test('the Podfile exists and is locked', () {
    expect(File('ios/Podfile').existsSync(), isTrue);
    expect(File('ios/Podfile.lock').existsSync(), isTrue);
  });

  test('the platform is iOS 15', () {
    expect(
      RegExp(
        r"^platform :ios, '15\.0'",
        multiLine: true,
      ).hasMatch(code()),
      isTrue,
    );
  });

  test('the Pods project and every pod are built for iOS 15', () {
    // Flutter.podspec declares iOS 13, which Xcode 27 rejects.
    final postInstall = RegExp(
      r'post_install do \|installer\|(.*?)\nend',
      dotAll: true,
    ).firstMatch(code());
    expect(postInstall, isNotNull, reason: 'no post_install hook');
    final body = postInstall!.group(1)!;

    expect(
      RegExp(
        r'installer\.pods_project\.build_configurations.*?'
        r"IPHONEOS_DEPLOYMENT_TARGET'\] = '15\.0'",
        dotAll: true,
      ).hasMatch(body),
      isTrue,
      reason: 'the Pods project itself is not forced to iOS 15',
    );
    expect(
      RegExp(
        r'target\.build_configurations.*?'
        r"IPHONEOS_DEPLOYMENT_TARGET'\] = '15\.0'",
        dotAll: true,
      ).hasMatch(body),
      isTrue,
      reason: 'the pod targets are not forced to iOS 15',
    );
  });

  test('every configuration is mapped to a CocoaPods mode', () {
    final block = RegExp(
      r"project 'Runner', \{(.*?)\}",
      dotAll: true,
    ).firstMatch(code());
    expect(block, isNotNull, reason: "no project 'Runner' mapping");

    final mapping = {
      for (final m in RegExp(
        r"'([^']+)'\s*=>\s*:(\w+)",
      ).allMatches(block!.group(1)!))
        m.group(1)!: m.group(2)!,
    };

    expect(mapping, {
      for (final mode in modes) ...{
        mode: mode == 'Debug' ? 'debug' : 'release',
        for (final flavor in flavors)
          '$mode-$flavor': mode == 'Debug' ? 'debug' : 'release',
      },
    });
  });

  group('flavor xcconfig files include their own Pods settings', () {
    for (final mode in modes) {
      for (final flavor in flavors) {
        test('$mode-$flavor', () {
          final content = File(
            'ios/Flutter/$mode-$flavor.xcconfig',
          ).readAsStringSync();
          final name = '$mode-$flavor'.toLowerCase();

          expect(
            content,
            contains(
              '$podsInclude/Pods-Runner.$name.xcconfig"',
            ),
          );
        });
      }
    }

    test('the plain Debug and Release files include theirs', () {
      for (final mode in ['Debug', 'Release']) {
        final content = File('ios/Flutter/$mode.xcconfig').readAsStringSync();

        expect(
          content,
          contains(
            '$podsInclude/Pods-Runner.${mode.toLowerCase()}.xcconfig"',
          ),
        );
      }
    });
  });
}
