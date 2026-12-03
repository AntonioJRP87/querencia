import 'package:flutter_test/flutter_test.dart';

import 'layer_rules.dart';

List<String> rulesFor(String file, List<String> imports) =>
    checkLayerDependencies({file: imports}).map((v) => v.rule).toList();

void main() {
  group('domain layer', () {
    const file = 'lib/features/farm/domain/entities/animal.dart';

    test(
      'may use pure Dart, fpdart, freezed_annotation, core/errors and core/time',
      () {
        expect(
          rulesFor(file, [
            'dart:async',
            'package:fpdart/fpdart.dart',
            'package:equatable/equatable.dart',
            'package:freezed_annotation/freezed_annotation.dart',
            'package:querencia/core/errors/failure.dart',
            'package:querencia/core/time/game_clock.dart',
            '../repositories/animal_repository.dart',
          ]),
          isEmpty,
        );
      },
    );

    test('must not import its own or another feature data layer', () {
      expect(
        rulesFor(file, ['../../data/animal_model.dart']),
        ['domain-independent'],
      );
      expect(
        rulesFor(file, ['package:querencia/features/farm/data/a.dart']),
        ['domain-independent'],
      );
      expect(
        rulesFor(file, ['package:querencia/features/crops/data/a.dart']),
        ['domain-independent'],
      );
    });

    test('must not import presentation', () {
      expect(
        rulesFor(file, ['package:querencia/features/farm/presentation/a.dart']),
        ['domain-independent'],
      );
    });

    test('must not import Flutter or dart:ui and dart:io', () {
      for (final import in [
        'package:flutter/material.dart',
        'package:flutter_bloc/flutter_bloc.dart',
        'package:flutter_localizations/flutter_localizations.dart',
        'dart:ui',
        'dart:io',
      ]) {
        expect(rulesFor(file, [import]), [
          'domain-independent',
        ], reason: import);
      }
    });

    test('must not import Drift, Bloc, get_it, go_router or Flame', () {
      for (final import in [
        'package:drift/drift.dart',
        'package:bloc/bloc.dart',
        'package:get_it/get_it.dart',
        'package:go_router/go_router.dart',
        'package:flame/game.dart',
      ]) {
        expect(rulesFor(file, [import]), [
          'domain-independent',
        ], reason: import);
      }
    });

    test('must not import other core areas', () {
      for (final area in ['ui', 'di', 'router', 'app', 'l10n', 'config']) {
        expect(
          rulesFor(file, ['package:querencia/core/$area/x.dart']),
          ['domain-independent'],
          reason: area,
        );
      }
    });
  });

  group('presentation layer', () {
    const file = 'lib/features/farm/presentation/bloc/farm_bloc.dart';

    test('may use domain, Bloc and Flutter', () {
      expect(
        rulesFor(file, [
          'package:flutter/material.dart',
          'package:flutter_bloc/flutter_bloc.dart',
          'package:querencia/features/farm/domain/usecases/feed.dart',
          'package:querencia/features/crops/domain/entities/crop.dart',
          'package:querencia/core/ui/app_theme.dart',
        ]),
        isEmpty,
      );
    });

    test('must not import a data layer, its own or another', () {
      expect(
        rulesFor(file, ['package:querencia/features/farm/data/a.dart']),
        ['presentation-no-data'],
      );
      expect(
        rulesFor(file, ['package:querencia/features/crops/data/a.dart']),
        ['presentation-no-data'],
      );
      expect(
        rulesFor(file, ['../../data/a.dart']),
        ['presentation-no-data'],
      );
    });

    test('must not import Drift', () {
      expect(
        rulesFor(file, ['package:drift/drift.dart']),
        ['presentation-no-data'],
      );
    });
  });

  group('data layer', () {
    test('may use Drift and implement its own domain', () {
      expect(
        rulesFor('lib/features/farm/data/repositories/farm_repo.dart', [
          'package:drift/drift.dart',
          'dart:io',
          'package:querencia/features/farm/domain/repositories/r.dart',
          'package:querencia/core/errors/guard.dart',
        ]),
        isEmpty,
      );
    });
  });

  group('game layer', () {
    const file = 'lib/game/querencia_game.dart';

    test('may use domain use cases and entities and Flame', () {
      expect(
        rulesFor(file, [
          'package:flame/game.dart',
          'package:querencia/features/farm/domain/usecases/feed.dart',
          'package:querencia/features/farm/domain/entities/animal.dart',
        ]),
        isEmpty,
      );
    });

    test('must not import data or presentation', () {
      expect(
        rulesFor(file, ['package:querencia/features/farm/data/a.dart']),
        ['game-use-cases-only'],
      );
      expect(
        rulesFor(file, ['package:querencia/features/farm/presentation/a.dart']),
        ['game-use-cases-only'],
      );
    });

    test('must not import Drift or the dependency container', () {
      expect(
        rulesFor(file, ['package:drift/drift.dart']),
        ['game-use-cases-only'],
      );
      expect(
        rulesFor(file, ['package:querencia/core/di/injection_container.dart']),
        ['game-use-cases-only'],
      );
    });
  });

  group('core', () {
    test('must not import features', () {
      for (final area in ['errors', 'l10n', 'ui', 'time', 'config']) {
        expect(
          rulesFor('lib/core/$area/x.dart', [
            'package:querencia/features/farm/domain/a.dart',
          ]),
          ['core-no-features'],
          reason: area,
        );
      }
    });

    test(
      'di, router and app are composition roots and may import features',
      () {
        for (final area in ['di', 'router', 'app']) {
          expect(
            rulesFor('lib/core/$area/x.dart', [
              'package:querencia/features/farm/data/a.dart',
              'package:querencia/features/farm/presentation/a.dart',
            ]),
            isEmpty,
            reason: area,
          );
        }
      },
    );
  });

  group('entry points', () {
    test('are not restricted', () {
      expect(
        rulesFor('lib/main_dev.dart', [
          'package:querencia/features/debug_tools/presentation/a.dart',
          'package:querencia/features/farm/data/a.dart',
        ]),
        isEmpty,
      );
    });
  });

  group('extractImports', () {
    test('reads imports and exports and ignores comments', () {
      const source = '''
import 'dart:async';
import "package:fpdart/fpdart.dart" as fp;
export 'src/a.dart';
// import 'package:flutter/material.dart';
import 'a.dart'
    show A;
''';
      expect(extractImports(source), [
        'dart:async',
        'package:fpdart/fpdart.dart',
        'src/a.dart',
        'a.dart',
      ]);
    });
  });

  group('DateTime.now() (RF-26)', () {
    List<String> uses(Map<String, String> sources) =>
        checkDateTimeNow(sources).map((v) => v.file).toList();

    test('is allowed inside core/time', () {
      expect(
        uses({
          'lib/core/time/system_game_clock.dart': 'final n = DateTime.now();',
        }),
        isEmpty,
      );
    });

    test('is rejected anywhere else', () {
      expect(
        uses({
          'lib/features/farm/domain/a.dart': 'final n = DateTime.now();',
          'lib/core/ui/b.dart': 'final n = DateTime.now ();',
          'lib/game/c.dart': 'var x = DateTime . now();',
        }),
        [
          'lib/features/farm/domain/a.dart',
          'lib/core/ui/b.dart',
          'lib/game/c.dart',
        ],
      );
    });

    test('ignores comments, other methods and other classes', () {
      expect(
        uses({
          'lib/a.dart':
              '// DateTime.now() is forbidden here\n'
              '/* DateTime.now() */\n'
              'final a = DateTime(2026).now2;\n'
              'final b = clock.now();\n'
              'final c = MyDateTime.now();',
        }),
        isEmpty,
      );
    });
  });

  group('forbidden usages (RF-45)', () {
    List<String> usages(String source) => checkForbiddenUsages({
      'lib/a.dart': source,
    }).map((v) => v.rule).toList();

    test('rejects Cubit', () {
      expect(usages('class A extends Cubit<int> {}'), ['no-cubit']);
      expect(usages("import 'package:bloc/bloc.dart'; Cubit<int> c;"), [
        'no-cubit',
      ]);
    });

    test('still finds Cubit after a // that is inside a string', () {
      expect(
        usages(
          "const url = 'http://example.com'; class A extends Cubit<int> {}",
        ),
        ['no-cubit'],
      );
      expect(
        usages("const a = '/*'; class A extends Cubit<int> {} const b = '*/';"),
        ['no-cubit'],
      );
    });

    test('still ignores a real comment after a string', () {
      expect(usages("const a = 'x'; // Cubit is not used here"), isEmpty);
    });

    test('accepts Bloc and ignores Cubit in comments and words', () {
      expect(usages('class A extends Bloc<E, S> {}'), isEmpty);
      expect(usages('// we never use Cubit here\nclass A {}'), isEmpty);
      expect(usages('class MyCubitLike {}'), isEmpty);
    });

    test('rejects setState with logic', () {
      expect(
        usages('void f() { setState(() { if (a) { b = 1; } }); }'),
        ['no-setstate-logic'],
      );
      expect(
        usages('void f() { setState(() { a = 1; b = 2; }); }'),
        ['no-setstate-logic'],
      );
      expect(
        usages('void f() { setState(() => a = compute()); }'),
        ['no-setstate-logic'],
      );
    });

    test('accepts setState that only assigns one value', () {
      expect(usages('void f() { setState(() { _open = !_open; }); }'), isEmpty);
      expect(usages('void f() { setState(() => _open = !_open); }'), isEmpty);
    });
  });
}
