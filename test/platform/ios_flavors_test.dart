import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the iOS flavors: build configurations named `Mode-flavor`, their
/// xcconfig files and the shared schemes "dev" and "prod" that Flutter uses
/// for `--flavor`.
void main() {
  const flavors = ['dev', 'prod'];
  const modes = ['Debug', 'Release', 'Profile'];

  late String project;

  setUpAll(
    () => project = File(
      'ios/Runner.xcodeproj/project.pbxproj',
    ).readAsStringSync(),
  );

  String read(String path) => File(path).readAsStringSync();

  group('build configurations', () {
    for (final mode in modes) {
      for (final flavor in flavors) {
        test('$mode-$flavor exists for the project and both targets', () {
          final count = 'name = $mode-$flavor;'.allMatches(project).length;

          expect(count, 3);
        });
      }
    }

    test('the Runner target takes its bundle id from the flavor', () {
      expect(
        project,
        isNot(
          contains('PRODUCT_BUNDLE_IDENTIFIER = com.antoniojrp.querencia;'),
        ),
      );
      expect(
        r'PRODUCT_BUNDLE_IDENTIFIER = "$(APP_BUNDLE_ID)";'
            .allMatches(project)
            .length,
        9,
      );
      expect(
        'com.antoniojrp.querencia.RunnerTests'.allMatches(project).length,
        9,
      );
    });

    test('the display name comes from the flavor', () {
      final plist = read('ios/Runner/Info.plist');

      expect(
        plist,
        contains(
          '<key>CFBundleDisplayName</key>\n'
          '\t<string>\$(APP_DISPLAY_NAME)</string>',
        ),
      );
    });
  });

  group('xcconfig files', () {
    for (final mode in modes) {
      for (final flavor in flavors) {
        test('$mode-$flavor.xcconfig includes the mode, then the flavor', () {
          final content = read('ios/Flutter/$mode-$flavor.xcconfig');
          final base = mode == 'Debug' ? 'Debug.xcconfig' : 'Release.xcconfig';

          final includes = RegExp(
            '#include "([^"]+)"',
          ).allMatches(content).map((m) => m.group(1)).toList();

          expect(includes, [base, '$flavor.xcconfig']);
          expect(
            project,
            contains('path = Flutter/$mode-$flavor.xcconfig;'),
            reason: 'not referenced by the Xcode project',
          );
        });
      }
    }

    test('plain Debug and Release builds default to the prod values', () {
      expect(read('ios/Flutter/Debug.xcconfig'), contains('prod.xcconfig'));
      expect(read('ios/Flutter/Release.xcconfig'), contains('prod.xcconfig'));
    });
  });

  group('shared schemes', () {
    for (final flavor in flavors) {
      test('$flavor uses only its own build configurations', () {
        final scheme = read(
          'ios/Runner.xcodeproj/xcshareddata/xcschemes/$flavor.xcscheme',
        );

        final configurations = RegExp(
          'buildConfiguration = "([^"]+)"',
        ).allMatches(scheme).map((m) => m.group(1)!).toList();

        expect(configurations, isNotEmpty);
        expect(
          configurations.every((name) => name.endsWith('-$flavor')),
          isTrue,
          reason: '$configurations',
        );
        expect(
          configurations,
          containsAll(['Debug-$flavor', 'Release-$flavor', 'Profile-$flavor']),
        );
      });
    }
  });
}
