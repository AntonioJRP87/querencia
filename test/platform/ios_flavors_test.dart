import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the iOS flavors: build configurations named `Mode-flavor`, their
/// xcconfig files and the shared schemes `dev` and `prod` that Flutter uses
/// for `--flavor`. The Xcode project is parsed into its objects, so the
/// checks do not depend on how the file is formatted.
void main() {
  const flavors = ['dev', 'prod'];
  const modes = ['Debug', 'Release', 'Profile'];
  const runnerTestsId = 'com.antoniojrp.querencia.RunnerTests';

  late String project;
  late Map<String, _Configuration> configurations;
  late Map<String, List<String>> lists;

  setUpAll(() {
    project = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    configurations = _parseConfigurations(project);
    lists = _parseLists(project);
  });

  String read(String path) => File(path).readAsStringSync();

  /// Names of the configurations that belong to the list of [owner].
  List<String> namesOf(String owner) => [
    for (final id in lists[owner]!) configurations[id]!.name,
  ];

  /// The configurations of the list of [owner], by name.
  Map<String, _Configuration> byName(String owner) => {
    for (final id in lists[owner]!)
      configurations[id]!.name: configurations[id]!,
  };

  final expectedNames = {
    for (final mode in modes) ...[mode, for (final f in flavors) '$mode-$f'],
  };

  group('project structure', () {
    test('has the three configuration lists', () {
      expect(lists.keys.toSet(), {
        'PBXProject "Runner"',
        'PBXNativeTarget "Runner"',
        'PBXNativeTarget "RunnerTests"',
      });
    });

    for (final owner in [
      'PBXProject "Runner"',
      'PBXNativeTarget "Runner"',
      'PBXNativeTarget "RunnerTests"',
    ]) {
      test('$owner has every mode, plain and for each flavor', () {
        final names = namesOf(owner);

        expect(names.toSet(), expectedNames);
        expect(names, hasLength(expectedNames.length), reason: 'repeated');
      });
    }

    test('no object id is defined twice', () {
      final ids = RegExp(
        r'^\t\t([0-9A-F]{24}) /\* .*? \*/ = \{',
        multiLine: true,
      ).allMatches(project).map((m) => m.group(1)!).toList();

      expect(ids.toSet(), hasLength(ids.length));
    });

    test('every id in a list is a defined configuration', () {
      for (final ids in lists.values) {
        expect(ids.every(configurations.containsKey), isTrue);
      }
    });
  });

  group('Runner target', () {
    late Map<String, _Configuration> runner;

    setUpAll(() => runner = byName('PBXNativeTarget "Runner"'));

    for (final mode in modes) {
      final base = mode == 'Debug' ? 'Debug.xcconfig' : 'Release.xcconfig';

      test('$mode uses $base and takes its id from the flavor', () {
        expect(runner[mode]!.baseFile, base);
        expect(runner[mode]!.bundleId, r'"$(APP_BUNDLE_ID)"');
      });

      for (final flavor in flavors) {
        test('$mode-$flavor uses its own xcconfig and the flavor id', () {
          expect(runner['$mode-$flavor']!.baseFile, '$mode-$flavor.xcconfig');
          expect(runner['$mode-$flavor']!.bundleId, r'"$(APP_BUNDLE_ID)"');
        });
      }
    }

    test('the display name comes from the flavor', () {
      expect(
        read('ios/Runner/Info.plist'),
        contains(
          '<key>CFBundleDisplayName</key>\n'
          '\t<string>\$(APP_DISPLAY_NAME)</string>',
        ),
      );
    });
  });

  group('RunnerTests target', () {
    test('keeps its own bundle id and only the Pods xcconfig of its mode', () {
      final tests = byName('PBXNativeTarget "RunnerTests"');

      expect(tests, hasLength(expectedNames.length));
      for (final entry in tests.entries) {
        expect(entry.value.bundleId, runnerTestsId);
        expect(
          entry.value.baseFile,
          'Pods-RunnerTests.${entry.key.toLowerCase()}.xcconfig',
        );
      }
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
            RegExp(
              'path = "?Flutter/$mode-$flavor\\.xcconfig"?;',
            ).hasMatch(project),
            isTrue,
            reason: 'not referenced by the Xcode project',
          );
        });
      }
    }

    test('plain Debug and Release builds default to the prod values', () {
      expect(read('ios/Flutter/Debug.xcconfig'), contains('prod.xcconfig'));
      expect(read('ios/Flutter/Release.xcconfig'), contains('prod.xcconfig'));
    });

    test('each flavor defines its bundle id and display name', () {
      String setting(String file, String name) => RegExp(
        '^$name\\s*=\\s*(.+)\$',
        multiLine: true,
      ).firstMatch(read('ios/Flutter/$file'))!.group(1)!.trim();

      expect(
        setting('dev.xcconfig', 'APP_BUNDLE_ID'),
        'com.antoniojrp.querencia.dev',
      );
      expect(setting('dev.xcconfig', 'APP_DISPLAY_NAME'), 'Querencia Dev');
      expect(
        setting('prod.xcconfig', 'APP_BUNDLE_ID'),
        'com.antoniojrp.querencia',
      );
      expect(setting('prod.xcconfig', 'APP_DISPLAY_NAME'), 'Querencia');
    });
  });

  group('shared schemes', () {
    // Which mode each action of a scheme must use.
    const modeOfAction = {
      'TestAction': 'Debug',
      'LaunchAction': 'Debug',
      'ProfileAction': 'Profile',
      'AnalyzeAction': 'Debug',
      'ArchiveAction': 'Release',
    };

    for (final flavor in flavors) {
      test(
        '$flavor builds, runs, profiles and archives with its own modes',
        () {
          final scheme = read(
            'ios/Runner.xcodeproj/xcshareddata/xcschemes/$flavor.xcscheme',
          );

          final used = {
            for (final m in RegExp(
              r'<(\w+Action)\s[^>]*?buildConfiguration = "([^"]+)"',
            ).allMatches(scheme))
              m.group(1)!: m.group(2)!,
          };

          expect(used, {
            for (final e in modeOfAction.entries) e.key: '${e.value}-$flavor',
          });
        },
      );

      test('$flavor only uses configurations the Runner target has', () {
        final scheme = read(
          'ios/Runner.xcodeproj/xcshareddata/xcschemes/$flavor.xcscheme',
        );
        final runnerNames = namesOf('PBXNativeTarget "Runner"').toSet();

        final used = RegExp(
          'buildConfiguration = "([^"]+)"',
        ).allMatches(scheme).map((m) => m.group(1)!);

        expect(used.toSet().difference(runnerNames), isEmpty);
      });
    }
  });
}

class _Configuration {
  _Configuration({required this.name, this.baseFile, this.bundleId});

  final String name;

  /// File name of the base xcconfig, if the configuration has one.
  final String? baseFile;

  final String? bundleId;
}

Map<String, _Configuration> _parseConfigurations(String project) {
  final result = <String, _Configuration>{};
  final blocks = RegExp(
    r'\t\t([0-9A-F]{24}) /\* [^*]+ \*/ = \{\n'
    r'\t\t\tisa = XCBuildConfiguration;(.*?)\n\t\t\};',
    dotAll: true,
  );
  for (final match in blocks.allMatches(project)) {
    final body = match.group(2)!;
    result[match.group(1)!] = _Configuration(
      name: _unquote(
        RegExp(r'\n\t\t\tname = ([^;]+);').firstMatch(body)!.group(1)!,
      ),
      baseFile: RegExp(
        r'baseConfigurationReference = [0-9A-F]{24} /\* ([^*]+) \*/;',
      ).firstMatch(body)?.group(1),
      bundleId: RegExp(
        'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);',
      ).firstMatch(body)?.group(1),
    );
  }
  return result;
}

Map<String, List<String>> _parseLists(String project) {
  final result = <String, List<String>>{};
  final blocks = RegExp(
    r'/\* Build configuration list for ([^*]+) \*/ = \{\n'
    r'\t\t\tisa = XCConfigurationList;\n'
    r'\t\t\tbuildConfigurations = \((.*?)\t\t\t\);',
    dotAll: true,
  );
  for (final match in blocks.allMatches(project)) {
    result[match.group(1)!.trim()] = RegExp(
      r'([0-9A-F]{24}) /\*',
    ).allMatches(match.group(2)!).map((m) => m.group(1)!).toList();
  }
  return result;
}

/// Xcode writes names with a hyphen between quotes; `pod install` rewrites the
/// project in that form, so both are accepted.
String _unquote(String value) => value.replaceAll('"', '');
