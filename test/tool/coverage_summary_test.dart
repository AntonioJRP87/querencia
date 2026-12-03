import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Runs `tool/coverage_summary.sh` on small lcov files and checks its exit
/// code (what blocks the continuous integration) and what it reports.
void main() {
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('querencia_cov_'));

  tearDown(() => folder.deleteSync(recursive: true));

  /// An lcov file: each entry is a source file with its lines found and hit.
  String lcov(Map<String, (int found, int hit)> files) => [
    for (final entry in files.entries)
      [
        'SF:${entry.key}',
        'LF:${entry.value.$1}',
        'LH:${entry.value.$2}',
        'end_of_record',
      ].join('\n'),
  ].join('\n');

  /// Runs the script and returns its exit code and what it wrote.
  ({int code, String summary, String stdout}) run(
    String? content, {
    Map<String, String> environment = const {},
    bool toSummaryFile = true,
  }) {
    final lcovFile = File('${folder.path}/lcov.info');
    if (content != null) lcovFile.writeAsStringSync(content);
    final summaryFile = File('${folder.path}/summary.md');
    // Without the environment of the test run: in the CI it already has a
    // GITHUB_STEP_SUMMARY (and a developer may have COVERAGE_* set).
    final result = Process.runSync(
      'bash',
      ['tool/coverage_summary.sh', lcovFile.path],
      includeParentEnvironment: false,
      environment: {
        'PATH': Platform.environment['PATH'] ?? '/usr/bin:/bin',
        if (toSummaryFile) 'GITHUB_STEP_SUMMARY': summaryFile.path,
        ...environment,
      },
    );
    return (
      code: result.exitCode,
      summary: summaryFile.existsSync() ? summaryFile.readAsStringSync() : '',
      stdout: '${result.stdout}',
    );
  }

  const global = 'lib/core/a.dart';
  const domain = 'lib/features/farm/domain/entities/animal.dart';

  group('above the minimums', () {
    test('passes and reports both percentages', () {
      final r = run(lcov({global: (100, 90), domain: (100, 95)}));

      expect(r.code, 0);
      expect(r.summary, contains('### Coverage'));
      expect(r.summary, contains('92.5 %'));
      expect(r.summary, contains('95.0 %'));
      expect(r.summary, isNot(contains('below')));
    });

    test('says the minimums block the integration, not that they inform', () {
      final r = run(lcov({global: (100, 90), domain: (100, 95)}));

      expect(r.summary, isNot(contains('Informational')));
      expect(r.summary, isNot(contains('do not fail')));
      expect(r.summary, contains('60 %'));
      expect(r.summary, contains('80 %'));
    });
  });

  group('the global minimum of 60 %', () {
    test('exactly 60 % passes (the domain counts in the global)', () {
      // 240 of 400 lines is 60.0 %; the domain is exactly at its own limit.
      final r = run(lcov({global: (300, 160), domain: (100, 80)}));

      expect(r.code, 0);
      expect(r.summary, contains('60.0 %'));
    });

    test('just below fails and the summary says so', () {
      // 239 of 400 lines is 59.75 %.
      final r = run(lcov({global: (300, 159), domain: (100, 80)}));

      expect(r.code, isNot(0));
      expect(r.summary, contains('below'));
    });

    test('far below fails', () {
      expect(run(lcov({global: (100, 10), domain: (10, 10)})).code, isNot(0));
    });
  });

  group('the domain minimum of 80 %', () {
    test('exactly 80 % passes', () {
      final r = run(lcov({global: (100, 100), domain: (100, 80)}));

      expect(r.code, 0);
    });

    test('just below fails and the summary says so', () {
      final r = run(lcov({global: (100, 100), domain: (1000, 799)}));

      expect(r.code, isNot(0));
      expect(r.summary, contains('below'));
    });

    test('only files in features/*/domain count as domain', () {
      final r = run(
        lcov({
          global: (1000, 1000),
          'lib/features/farm/data/repo.dart': (100, 0),
          'lib/features/farm/presentation/page.dart': (100, 0),
          domain: (100, 85),
        }),
      );

      // The domain is 85 %: the data and presentation files do not count.
      expect(r.code, 0);
      expect(r.summary, contains('85.0 %'));
    });

    test('the domain of every feature is added up', () {
      final r = run(
        lcov({
          global: (100, 100),
          'lib/features/farm/domain/a.dart': (100, 100),
          'lib/features/house/domain/b.dart': (100, 70),
        }),
      );

      expect(r.code, 0);
      expect(r.summary, contains('85.0 %'));
    });

    test('one feature below drags the sum under the minimum', () {
      final r = run(
        lcov({
          global: (100, 100),
          'lib/features/farm/domain/a.dart': (100, 100),
          'lib/features/house/domain/b.dart': (100, 50),
        }),
      );

      expect(r.code, isNot(0));
      expect(r.summary, contains('75.0 %'));
    });
  });

  group('a domain with no lines yet', () {
    test('says there is no data and does not block', () {
      final r = run(lcov({global: (100, 90)}));

      expect(r.code, 0);
      expect(r.summary, contains('sin datos'));
    });

    test('blocks as soon as it has lines below the minimum', () {
      final r = run(lcov({global: (100, 90), domain: (10, 1)}));

      expect(r.code, isNot(0));
    });
  });

  group('both below', () {
    test('fails and flags both', () {
      final r = run(lcov({global: (100, 10), domain: (100, 10)}));

      expect(r.code, isNot(0));
      expect('below'.allMatches(r.summary), hasLength(2));
    });
  });

  group('generated code does not count', () {
    test('a generated file with no coverage does not lower the global', () {
      final r = run(
        lcov({
          global: (100, 70),
          'lib/core/l10n/generated/app_localizations.dart': (1000, 0),
          'lib/core/database/app_database.g.dart': (1000, 0),
          'lib/core/time/catch_up.freezed.dart': (1000, 0),
          domain: (10, 10),
        }),
      );

      expect(r.code, 0);
      // 80 of 110 lines: the generated files are not measured.
      expect(r.summary, contains('72.7 %'));
    });

    test('nor does generated code inside the domain', () {
      final r = run(
        lcov({
          global: (100, 100),
          domain: (100, 90),
          'lib/features/farm/domain/entities/animal.freezed.dart': (500, 0),
        }),
      );

      expect(r.code, 0);
      expect(r.summary, contains('90.0 %'));
    });

    test('a file that only looks generated by its name is counted', () {
      final r = run(
        lcov({
          global: (100, 100),
          'lib/core/generated_names.dart': (100, 0),
          domain: (10, 10),
        }),
      );

      expect(r.code, isNot(0));
    });
  });

  group('without usable data', () {
    test('a missing file fails', () {
      final r = run(null);

      expect(r.code, isNot(0));
      expect(r.summary, contains('No coverage data'));
    });

    test('an empty file fails', () {
      expect(run('').code, isNot(0));
    });

    test('a file with only generated code fails: nothing was measured', () {
      final r = run(
        lcov({'lib/core/l10n/generated/app_localizations.dart': (100, 100)}),
      );

      expect(r.code, isNot(0));
    });
  });

  group('where it writes', () {
    test('to the standard output when there is no step summary', () {
      final r = run(
        lcov({global: (100, 90), domain: (100, 95)}),
        toSummaryFile: false,
      );

      expect(r.code, 0);
      expect(r.stdout, contains('### Coverage'));
      expect(r.summary, isEmpty);
    });
  });

  group('the minimums can be changed with the environment', () {
    test('a stricter global minimum fails what 60 % allowed', () {
      final r = run(
        lcov({global: (100, 70), domain: (100, 100)}),
        environment: {'COVERAGE_GLOBAL_MIN': '90'},
      );

      expect(r.code, isNot(0));
      expect(r.summary, contains('90 %'));
    });
  });
}
