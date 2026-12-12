import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';
import 'package:querencia/core/database/database_opener.dart';
import 'package:querencia/core/di/deferred_use_case.dart';
import 'package:querencia/core/di/flavor_extensions_of.dart';
import 'package:querencia/core/di/injection_container.dart';
import 'package:querencia/core/di/register_debug_tools.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/router/route_names.dart';
import 'package:querencia/core/time/adjustable_game_clock.dart';
import 'package:querencia/core/time/catch_up.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/system_game_clock.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/animal_art/domain/repositories/animal_art_repository.dart';
import 'package:querencia/features/animal_art/domain/usecases/load_animal_art.dart';
import 'package:querencia/features/controls/domain/repositories/controls_repository.dart';
import 'package:querencia/features/controls/domain/usecases/load_controls_setup.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_bloc.dart';
import 'package:querencia/features/controls/presentation/pages/controls_test_page.dart';
import 'package:querencia/features/debug_tools/presentation/bloc/debug_menu_bloc.dart';
import 'package:querencia/features/map/domain/repositories/map_repository.dart';
import 'package:querencia/features/map/domain/usecases/load_map.dart';
import 'package:querencia/features/map/presentation/bloc/map_test_bloc.dart';
import 'package:querencia/features/map/presentation/pages/map_test_page.dart';
import 'package:querencia/features/session/domain/usecases/load_dev_time_state.dart';
import 'package:querencia/features/session/domain/usecases/restore_dev_time.dart';
import 'package:querencia/features/session/domain/usecases/save_dev_time_state.dart';
import 'package:querencia/features/session/domain/usecases/save_last_played.dart';
import 'package:querencia/features/session/domain/usecases/simulate_absence.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';
import 'package:querencia/features/world_scene/domain/repositories/world_scene_repository.dart';
import 'package:querencia/features/world_scene/domain/usecases/load_world_scene.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_bloc.dart';

class _MockStartupBloc extends MockBloc<StartupEvent, StartupState>
    implements StartupBloc {}

class _MockAutosaveBloc extends MockBloc<AutosaveEvent, AutosaveState>
    implements AutosaveBloc {}

class _MockLocaleBloc extends MockBloc<LocaleEvent, LocaleState>
    implements LocaleBloc {}

/// The registrations of the dev and prod entry points, on a database in a
/// temporary folder.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('querencia_dev_'));

  tearDown(() async {
    getIt.allowReassignment = false;
    await resetDependencies();
    if (folder.existsSync()) folder.deleteSync(recursive: true);
  });

  /// Like `main_dev` (with the debugging tools) or like `main_prod` (without).
  Future<void> configure({required bool dev}) => configureDependencies(
    AppConfig(dev ? Flavor.dev : Flavor.prod),
    extra: [
      (GetIt container) {
        container
          ..allowReassignment = true
          ..registerLazySingleton<DatabaseOpener>(
            () => DatabaseOpener(
              directory: () async => folder,
              logger: container<AppLogger>(),
            ),
          );
      },
      if (dev) registerDebugTools,
    ],
  );

  Future<CatchUp> start() async {
    final startup = getIt<StartupBloc>()..add(const StartupRequested());
    final state = await startup.stream.firstWhere(
      (s) => s is! StartupInProgress,
    );
    await startup.close();
    return (state as StartupReady).catchUp;
  }

  Future<void> closeDatabase() => getIt<DatabaseOpener>().database.close();

  group('the prod flavor', () {
    test('uses the system clock and has no debugging tools', () async {
      await configure(dev: false);

      expect(getIt<GameClock>(), isA<SystemGameClock>());
      expect(getIt.isRegistered<AdjustableGameClock>(), isFalse);
      expect(getIt.isRegistered<SimulateAbsence>(), isFalse);
      expect(getIt.isRegistered<RestoreDevTime>(), isFalse);
    });

    test('adds no routes, wrapper, controls or startup steps', () async {
      await configure(dev: false);

      final extensions = flavorExtensionsOf(getIt);

      expect(extensions.routes, isEmpty);
      expect(extensions.aboveRouter, isNull);
      expect(extensions.homeTestControls, isNull);
      expect(extensions.afterDatabaseOpen, isEmpty);
    });

    test('has no test map: no route, no use case, no bloc', () async {
      await configure(dev: false);

      expect(getIt.isRegistered<LoadMap>(), isFalse);
      expect(getIt.isRegistered<MapRepository>(), isFalse);
      expect(getIt.isRegistered<MapTestBloc>(), isFalse);
      expect(
        getIt<GoRouter>().configuration
            .findMatch(Uri.parse(RoutePaths.mapTest))
            .isError,
        isTrue,
      );
    });

    test('has no big map: no route, no use case, no bloc', () async {
      await configure(dev: false);

      expect(getIt.isRegistered<LoadControlsSetup>(), isFalse);
      expect(getIt.isRegistered<ControlsRepository>(), isFalse);
      expect(getIt.isRegistered<ControlsTestBloc>(), isFalse);
      expect(
        getIt<GoRouter>().configuration
            .findMatch(Uri.parse(RoutePaths.controlsTest))
            .isError,
        isTrue,
      );
    });

    test('the router has no debug route', () async {
      await configure(dev: false);

      expect(
        getIt<GoRouter>().configuration
            .findMatch(Uri.parse(RoutePaths.debug))
            .isError,
        isTrue,
      );
    });
  });

  group('the dev flavor', () {
    test('the game clock is the adjustable one, for the whole app', () async {
      await configure(dev: true);

      expect(getIt<GameClock>(), isA<AdjustableGameClock>());
      expect(getIt<GameClock>(), same(getIt<AdjustableGameClock>()));
      expect(getIt<GameClock>(), same(getIt<GameClock>()));
    });

    test('adds the debug and test map routes, the wrapper, the controls and '
        'one startup step', () async {
      await configure(dev: true);

      final extensions = flavorExtensionsOf(getIt);

      expect(
        extensions.routes.map((r) => (r as GoRoute).path),
        [RoutePaths.debug, RoutePaths.mapTest, RoutePaths.controlsTest],
      );
      expect(extensions.aboveRouter, isNotNull);
      expect(extensions.homeTestControls, isNotNull);
      expect(extensions.afterDatabaseOpen, hasLength(1));
    });

    test('the router has the debug route', () async {
      await configure(dev: true);

      expect(
        getIt<GoRouter>().configuration
            .findMatch(Uri.parse(RoutePaths.debug))
            .isError,
        isFalse,
      );
    });

    test('the router has the test map route', () async {
      await configure(dev: true);

      expect(
        getIt<GoRouter>().configuration
            .findMatch(Uri.parse(RoutePaths.mapTest))
            .isError,
        isFalse,
      );
    });

    test('the map is registered: repository and use case are lazy '
        'singletons and the bloc is a factory', () async {
      await configure(dev: true);

      expect(getIt<MapRepository>(), same(getIt<MapRepository>()));
      expect(getIt<LoadMap>(), same(getIt<LoadMap>()));
      final first = getIt<MapTestBloc>();
      final second = getIt<MapTestBloc>();
      addTearDown(first.close);
      addTearDown(second.close);
      expect(first, isNot(same(second)));
    });

    test('the router has the big map route', () async {
      await configure(dev: true);

      expect(
        getIt<GoRouter>().configuration
            .findMatch(Uri.parse(RoutePaths.controlsTest))
            .isError,
        isFalse,
      );
    });

    test('the big map is registered: repository and use case are lazy '
        'singletons and the bloc is a factory', () async {
      await configure(dev: true);

      expect(getIt<ControlsRepository>(), same(getIt<ControlsRepository>()));
      expect(getIt<LoadControlsSetup>(), same(getIt<LoadControlsSetup>()));
      final first = getIt<ControlsTestBloc>();
      final second = getIt<ControlsTestBloc>();
      addTearDown(first.close);
      addTearDown(second.close);
      expect(first, isNot(same(second)));
    });

    test('has no art of animals: the prod app does not contain it', () async {
      await configure(dev: false);

      expect(getIt.isRegistered<LoadAnimalArt>(), isFalse);
      expect(getIt.isRegistered<AnimalArtRepository>(), isFalse);
    });

    test(
      'has no scenes with hens: the prod app does not contain them',
      () async {
        await configure(dev: false);

        expect(getIt.isRegistered<LoadWorldScene>(), isFalse);
        expect(getIt.isRegistered<WorldSceneRepository>(), isFalse);
      },
    );

    test('the scenes are registered: repository and use case are lazy '
        'singletons', () async {
      await configure(dev: true);

      expect(
        getIt<WorldSceneRepository>(),
        same(getIt<WorldSceneRepository>()),
      );
      expect(getIt<LoadWorldScene>(), same(getIt<LoadWorldScene>()));
    });

    test('the art of the animals is registered: repository and use case are '
        'lazy singletons', () async {
      await configure(dev: true);

      expect(getIt<AnimalArtRepository>(), same(getIt<AnimalArtRepository>()));
      expect(getIt<LoadAnimalArt>(), same(getIt<LoadAnimalArt>()));
    });

    test('the use cases of the tools are lazy singletons', () async {
      await configure(dev: true);
      expect((await getIt<DatabaseOpener>().open()).isRight(), isTrue);
      addTearDown(closeDatabase);

      expect(getIt<SimulateAbsence>(), same(getIt<SimulateAbsence>()));
      expect(getIt<LoadDevTimeState>(), same(getIt<LoadDevTimeState>()));
      expect(getIt<SaveDevTimeState>(), same(getIt<SaveDevTimeState>()));
      expect(getIt<RestoreDevTime>(), same(getIt<RestoreDevTime>()));
    });

    test('they need no open database to be registered', () async {
      await configure(dev: true);

      expect(getIt.isRegistered<SimulateAbsence>(), isTrue);
      expect(getIt.get<SimulateAbsence>, throwsStateError);
    });
  });

  group('the accelerated time between two openings of the game', () {
    test('the speed and the offset come back', () async {
      await configure(dev: true);
      await start();
      getIt<AdjustableGameClock>()
        ..setSpeed(60)
        ..skipDays(1);
      // The change is saved without anyone waiting for it.
      final saved = await _until(() async {
        final state = (await getIt<LoadDevTimeState>()(
          const NoParams(),
        )).getRight().toNullable()!;
        return state.speed == 60 && state.offset >= const Duration(days: 1);
      });
      expect(saved, isTrue, reason: 'the change was never saved');
      await closeDatabase();

      await resetDependencies();
      await configure(dev: true);
      await start();

      final clock = getIt<AdjustableGameClock>();
      expect(clock.speed, 60);
      expect(
        clock.offset,
        greaterThanOrEqualTo(const Duration(days: 1)),
      );
      await closeDatabase();
    });

    test('with the time accelerated when the game was closed, the next '
        'opening does not see a clock that went back', () async {
      await configure(dev: true);
      await start();
      getIt<AdjustableGameClock>()
        ..setSpeed(1440)
        ..skipDays(2);
      await _until(() async {
        final state = (await getIt<LoadDevTimeState>()(
          const NoParams(),
        )).getRight().toNullable()!;
        return state.speed == 1440;
      });
      // The game keeps saving the accelerated time as it runs.
      await getIt<SaveLastPlayed>()(const NoParams());
      await closeDatabase();

      await resetDependencies();
      await configure(dev: true);
      final catchUp = await start();

      expect(catchUp.clockWentBack, isFalse);
      await closeDatabase();
    });

    test('a simulated absence of three days is caught up on the next '
        'opening: 288 steps', () async {
      await configure(dev: true);
      await start();
      final simulated = await getIt<SimulateAbsence>()(3);
      expect(simulated.isRight(), isTrue);
      await closeDatabase();

      await resetDependencies();
      await configure(dev: true);
      final catchUp = await start();

      expect(catchUp.steps, greaterThanOrEqualTo(288));
      expect(catchUp.steps, lessThan(290));
      expect(catchUp.wasCapped, isFalse);
      await closeDatabase();
    });

    test('a simulated absence of three days is the same at any speed: with '
        'x1440 and progress that was never saved, still 288 steps', () async {
      await configure(dev: true);
      await start();
      final clock = getIt<AdjustableGameClock>()..setSpeed(1440);
      // 300 ms of real time are about 7 minutes of game time, not saved yet.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final debug = DebugMenuBloc(
        clock: clock,
        simulateAbsence: DeferredUseCase(getIt.get<SimulateAbsence>),
        autosaveBloc: _MockAutosaveBloc(),
        localeBloc: _MockLocaleBloc(),
        logger: getIt<AppLogger>(),
      )..add(const DebugMenuEvent.absenceSimulated(3));
      await debug.stream.firstWhere((state) => state.absenceSimulated);
      final saved = await _until(() async {
        final state = (await getIt<LoadDevTimeState>()(
          const NoParams(),
        )).getRight().toNullable()!;
        return state.offset >= const Duration(minutes: 5);
      });
      expect(saved, isTrue, reason: 'the progress was never saved');
      await debug.close();
      await closeDatabase();

      await resetDependencies();
      await configure(dev: true);
      final catchUp = await start();

      expect(catchUp.steps, greaterThanOrEqualTo(288));
      expect(catchUp.steps, lessThan(290));
      expect(catchUp.wasCapped, isFalse);
      await closeDatabase();
    });

    test('in prod nothing of this is kept or applied', () async {
      await configure(dev: false);
      final first = await start();
      expect(first, CatchUp.none);
      await closeDatabase();

      await resetDependencies();
      await configure(dev: false);
      final second = await start();

      expect(second.clockWentBack, isFalse);
      expect(getIt<GameClock>(), isA<SystemGameClock>());
      await closeDatabase();
    });
  });

  group('the test screen in dev', () {
    late _MockStartupBloc startup;
    late _MockAutosaveBloc autosave;
    late _MockLocaleBloc locale;

    setUpAll(() {
      registerFallbackValue(const AutosaveStarted());
      registerFallbackValue(const LocaleStarted());
    });

    setUp(() {
      startup = _MockStartupBloc();
      autosave = _MockAutosaveBloc();
      locale = _MockLocaleBloc();
      when(() => startup.state).thenReturn(const StartupReady(CatchUp.none));
      when(() => autosave.state).thenReturn(const AutosaveState());
      when(() => locale.state).thenReturn(
        const LocaleState(locale: Locale('es'), choice: null),
      );
    });

    Future<void> pumpApp(WidgetTester tester, {required bool dev}) async {
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Reads the assets of the app: real I/O, outside the fake time.
      await tester.runAsync(() => configure(dev: dev));

      final wrap = flavorExtensionsOf(getIt).aboveRouter;
      final app = MaterialApp.router(
        routerConfig: getIt<GoRouter>(),
        theme: AppTheme.light,
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      );
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<StartupBloc>.value(value: startup),
            BlocProvider<AutosaveBloc>.value(value: autosave),
            BlocProvider<LocaleBloc>.value(value: locale),
          ],
          child: wrap?.call(app) ?? app,
        ),
      );
      // The Flame game on this screen never stops, so nothing can settle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('shows the time controls and the button to the menu', (
      tester,
    ) async {
      await pumpApp(tester, dev: true);

      expect(find.text('Velocidad del tiempo'), findsOneWidget);
      expect(find.text('×60'), findsOneWidget);
      expect(find.text('Abrir menú de depuración'), findsOneWidget);
    });

    testWidgets('gives the debug menu bloc and the bloc of the world time '
        'above the router (spec 009, RF-45)', (tester) async {
      await pumpApp(tester, dev: true);

      final context = tester.element(find.text('Velocidad del tiempo'));
      expect(context.read<DebugMenuBloc>(), isA<DebugMenuBloc>());
      final worldTime = context.read<WorldTimeDebugBloc>();
      expect(worldTime.state, const WorldTimeDebugLoading());
    });

    testWidgets('shows the button of the test map', (tester) async {
      await pumpApp(tester, dev: true);

      expect(find.text('Abrir mapa'), findsOneWidget);
    });

    testWidgets('pressing the button opens the screen of the test map', (
      tester,
    ) async {
      await pumpApp(tester, dev: true);

      await tester.ensureVisible(find.text('Abrir mapa'));
      await tester.tap(find.text('Abrir mapa'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(MapTestPage), findsOneWidget);
      expect(find.text('Pantalla de prueba'), findsNothing);
    });

    testWidgets('shows the button of the big map', (tester) async {
      await pumpApp(tester, dev: true);

      expect(find.text('Mapa grande'), findsOneWidget);
    });

    testWidgets('pressing the button opens the screen of the big map', (
      tester,
    ) async {
      await pumpApp(tester, dev: true);

      await tester.ensureVisible(find.text('Mapa grande'));
      await tester.tap(find.text('Mapa grande'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(ControlsTestPage), findsOneWidget);
      expect(find.text('Pantalla de prueba'), findsNothing);
    });

    testWidgets('in prod shows none of it', (tester) async {
      await pumpApp(tester, dev: false);

      expect(find.text('Pantalla de prueba'), findsOneWidget);
      expect(find.text('Velocidad del tiempo'), findsNothing);
      expect(find.text('Abrir menú de depuración'), findsNothing);
      expect(find.text('Abrir mapa'), findsNothing);
      expect(find.text('Mapa grande'), findsNothing);
    });

    testWidgets('pressing a speed changes the game clock', (tester) async {
      await pumpApp(tester, dev: true);

      await tester.ensureVisible(find.text('×60'));
      await tester.tap(find.text('×60'));
      await tester.pump();

      expect(getIt<AdjustableGameClock>().speed, 60);
      expect(find.widgetWithText(FilledButton, '×60'), findsOneWidget);
    });

    testWidgets('the menu opens from the test screen and shows the same '
        'speed as the controls there', (tester) async {
      await pumpApp(tester, dev: true);
      await tester.ensureVisible(find.text('×1440'));
      await tester.tap(find.text('×1440'));
      await tester.pump();

      await tester.ensureVisible(find.text('Abrir menú de depuración'));
      await tester.tap(find.text('Abrir menú de depuración'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Menú de depuración'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, '×1440'), findsOneWidget);
    });

    testWidgets('a speed chosen in the menu is still there on the test '
        'screen: both read the same bloc', (tester) async {
      await pumpApp(tester, dev: true);
      await tester.ensureVisible(find.text('Abrir menú de depuración'));
      await tester.tap(find.text('Abrir menú de depuración'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.ensureVisible(find.text('×60'));
      await tester.tap(find.text('×60'));
      await tester.pump();
      await tester.tap(find.byType(BackButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Pantalla de prueba'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, '×60'), findsOneWidget);
    });

    testWidgets('simulating an absence stops the autosave first', (
      tester,
    ) async {
      await pumpApp(tester, dev: true);
      await tester.ensureVisible(find.text('Abrir menú de depuración'));
      await tester.tap(find.text('Abrir menú de depuración'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.ensureVisible(find.text('Simular una ausencia de 3 días'));
      await tester.tap(find.text('Simular una ausencia de 3 días'));
      await tester.pump();

      verify(() => autosave.add(any(that: isA<AutosaveSuspended>()))).called(1);
    });
  });
}

/// Waits, in real time, until [condition] holds (for something that runs in
/// the background); false if it never does.
Future<bool> _until(Future<bool> Function() condition) async {
  for (var i = 0; i < 100; i++) {
    if (await condition()) return true;
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  return false;
}
