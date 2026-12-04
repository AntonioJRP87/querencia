import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'layer_rules.dart';

/// Every file of `lib/` that [entry] imports, directly or not.
Set<String> reachableFrom(String entry) {
  final seen = <String>{};
  final pending = [entry];
  while (pending.isNotEmpty) {
    final file = pending.removeLast();
    if (!seen.add(file)) continue;
    final source = File(file);
    if (!source.existsSync()) continue;
    for (final raw in extractImports(source.readAsStringSync())) {
      final next = _resolve(file, raw);
      if (next != null) pending.add(next);
    }
  }
  return seen;
}

/// The path of an import inside `lib/`, or null for anything else.
String? _resolve(String file, String raw) {
  if (raw.startsWith('dart:')) return null;
  if (raw.startsWith('package:querencia/')) {
    return 'lib/${raw.substring('package:querencia/'.length)}';
  }
  if (raw.startsWith('package:')) return null;
  return Uri.parse('/$file').resolve(raw).path.substring(1);
}

/// What only the dev flavor may use (RF-20).
bool isDevOnly(String path) =>
    path.startsWith('lib/features/debug_tools/') ||
    // The test map (003b): every file of the map and of its game.
    path.startsWith('lib/features/map/') ||
    path.startsWith('lib/game/map/') ||
    // The big map with the controls and the camera (004b).
    path.startsWith('lib/features/controls/') ||
    path.startsWith('lib/features/camera/') ||
    path.startsWith('lib/game/controls/') ||
    const {
      'lib/core/time/adjustable_game_clock.dart',
      'lib/core/di/register_debug_tools.dart',
      'lib/core/di/register_map_test.dart',
      'lib/core/di/register_controls_test.dart',
      'lib/features/session/domain/usecases/simulate_absence.dart',
      'lib/features/session/domain/usecases/restore_dev_time.dart',
      'lib/features/session/domain/usecases/load_dev_time_state.dart',
      'lib/features/session/domain/usecases/save_dev_time_state.dart',
    }.contains(path);

void main() {
  final prod = reachableFrom('lib/main_prod.dart');
  final dev = reachableFrom('lib/main_dev.dart');

  group('the walk of the imports', () {
    test('finds the app from main_prod', () {
      expect(prod, contains('lib/core/app/bootstrap.dart'));
      expect(
        prod,
        contains(
          'lib/features/home_test/presentation/bloc/'
          'home_test_bloc.dart',
        ),
      );
      expect(prod.length, greaterThan(40));
    });

    test('follows relative imports as well as package imports', () {
      // Layer rules say domain files import their own folder relatively.
      expect(
        prod.where((p) => p.startsWith('lib/features/design_data/domain/')),
        isNotEmpty,
      );
    });
  });

  group('the prod flavor (RF-20)', () {
    test('main_prod reaches nothing of the debugging tools', () {
      final reached = prod.where(isDevOnly).toList()..sort();

      expect(reached, isEmpty, reason: reached.join('\n'));
    });

    test('and no file it reaches mentions the debugging tools', () {
      final mentions = [
        for (final path in prod)
          if (File(path).existsSync() &&
              RegExp(
                'debug_tools|AdjustableGameClock|registerDebugTools|'
                'registerMapTest|registerControlsTest',
              ).hasMatch(_withoutComments(File(path).readAsStringSync())))
            path,
      ];

      expect(mentions, isEmpty, reason: mentions.join('\n'));
    });
  });

  group('the dev flavor', () {
    test('main_dev does reach them, so the check above means something', () {
      final reached = dev.where(isDevOnly).toList();

      expect(
        reached,
        containsAll(<String>[
          'lib/core/di/register_debug_tools.dart',
          'lib/core/time/adjustable_game_clock.dart',
          'lib/features/debug_tools/presentation/pages/debug_menu_page.dart',
          'lib/features/debug_tools/presentation/widgets/debug_time_controls.dart',
          'lib/core/di/register_map_test.dart',
          'lib/features/map/presentation/pages/map_test_route.dart',
          'lib/features/map/domain/usecases/load_map.dart',
          'lib/game/map/map_game.dart',
          'lib/core/di/register_controls_test.dart',
          'lib/features/controls/presentation/pages/controls_test_route.dart',
          'lib/features/controls/domain/usecases/load_controls_setup.dart',
          'lib/features/camera/domain/services/camera_follow.dart',
          'lib/game/controls/controls_game.dart',
        ]),
      );
    });

    test('the controls and the camera are only reached from main_dev', () {
      final reached = prod
          .where(
            (p) =>
                p.startsWith('lib/features/controls/') ||
                p.startsWith('lib/features/camera/') ||
                p.startsWith('lib/game/controls/') ||
                p == 'lib/core/di/register_controls_test.dart',
          )
          .toList();

      expect(reached, isEmpty, reason: reached.join('\n'));
    });

    test('the test map is only reached from main_dev (RF-6)', () {
      final reached = prod
          .where(
            (p) =>
                p.startsWith('lib/features/map/') ||
                p.startsWith('lib/game/map/') ||
                p == 'lib/core/di/register_map_test.dart',
          )
          .toList();

      expect(reached, isEmpty, reason: reached.join('\n'));
    });
  });
}

String _withoutComments(String source) => source
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');
