import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the shape of `.github/workflows/ci.yml` (RF-37 and RF-38): the
/// required `check` job stays as it was, and the builds only run on a push.
void main() {
  final workflow = File('.github/workflows/ci.yml').readAsStringSync();

  /// The text of the job called [name], up to the next job or the end.
  String job(String name) {
    final start = RegExp(
      '^  $name:\\s*\$',
      multiLine: true,
    ).firstMatch(workflow);
    expect(start, isNotNull, reason: 'there is no job "$name"');
    final rest = workflow.substring(start!.end);
    final next = RegExp(
      r'^  [a-z][\w-]*:\s*$',
      multiLine: true,
    ).firstMatch(rest);
    return next == null ? rest : rest.substring(0, next.start);
  }

  group('the check job (the one the branches require)', () {
    test('keeps its name and its steps', () {
      final check = job('check');

      expect(check, contains('runs-on: ubuntu-latest'));
      expect(check, contains('dart format --set-exit-if-changed .'));
      expect(check, contains('flutter analyze'));
      expect(check, contains('flutter test --coverage'));
      expect(check, contains('tool/coverage_summary.sh'));
    });

    test('runs on pull requests and on pushes, to develop and main', () {
      expect(
        workflow,
        contains('pull_request:\n    branches: [develop, main]'),
      );
      expect(workflow, contains('push:\n    branches: [develop, main]'));
    });

    test('does not wait for the builds nor depend on them', () {
      expect(job('check'), isNot(contains('needs:')));
    });
  });

  for (final entry in {
    'build-android': (
      runner: 'ubuntu-latest',
      command:
          r'flutter build apk --flavor ${{ matrix.flavor }} '
          r'-t lib/main_${{ matrix.flavor }}.dart',
    ),
    'build-ios': (
      runner: 'macos-latest',
      command:
          r'flutter build ios --flavor ${{ matrix.flavor }} '
          r'-t lib/main_${{ matrix.flavor }}.dart --no-codesign',
    ),
  }.entries) {
    group('the ${entry.key} job', () {
      late String text;

      setUp(() => text = job(entry.key));

      test('only runs when a change is integrated (a push)', () {
        expect(text, contains("if: github.event_name == 'push'"));
      });

      test('waits for the checks to pass', () {
        expect(text, contains('needs: check'));
      });

      test('builds the dev and the prod flavor', () {
        expect(text, contains('matrix:'));
        expect(text, contains('flavor: [dev, prod]'));
      });

      test('runs the build of the flavor with its entry point', () {
        expect(text, contains(entry.value.command));
      });

      test('runs on ${entry.value.runner}', () {
        expect(text, contains('runs-on: ${entry.value.runner}'));
      });

      test('uses the Flutter version of the workflow', () {
        expect(text, contains(r'flutter-version: ${{ env.FLUTTER_VERSION }}'));
      });

      test('has a time limit', () {
        expect(text, contains('timeout-minutes:'));
      });
    });
  }

  group('what the workflow is allowed to do', () {
    test('every action is pinned to a full commit', () {
      final uses = RegExp(
        r'^\s*-?\s*uses:\s*(\S+)',
        multiLine: true,
      ).allMatches(workflow).map((m) => m.group(1)!).toList();

      expect(uses, isNotEmpty);
      for (final action in uses) {
        expect(action, matches(RegExp(r'^[\w.-]+/[\w.-]+@[0-9a-f]{40}$')));
      }
    });

    test('the builds use the same actions as the check, and no others', () {
      final checkActions = RegExp(r'uses:\s*(\S+)')
          .allMatches(job('check'))
          .map((m) => m.group(1)!.split('@').first)
          .toSet();
      final buildActions = {
        for (final name in ['build-android', 'build-ios'])
          ...RegExp(
            r'uses:\s*(\S+)',
          ).allMatches(job(name)).map((m) => m.group(1)!.split('@').first),
      };

      expect(checkActions.containsAll(buildActions), isTrue);
    });

    test('no secrets and no permissions beyond reading the code', () {
      expect(workflow, isNot(contains('secrets.')));
      expect(
        RegExp(r'^\s*permissions:', multiLine: true).allMatches(workflow),
        hasLength(1),
      );
      expect(workflow, contains('permissions:\n  contents: read'));
    });

    test('the builds do not publish or sign anything', () {
      for (final name in ['build-android', 'build-ios']) {
        final text = job(name);
        expect(text, isNot(contains('upload-artifact')));
        expect(text, isNot(contains('keystore')));
        expect(text, isNot(contains('release create')));
      }
      expect(job('build-ios'), contains('--no-codesign'));
    });
  });
}
