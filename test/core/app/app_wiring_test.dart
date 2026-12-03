import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/app/app.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/router/app_router.dart';
import 'package:querencia/core/time/catch_up.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';

import '../../support/fake_has_saved_game.dart';

class _MockStartupBloc extends MockBloc<StartupEvent, StartupState>
    implements StartupBloc {}

class _MockLocaleBloc extends MockBloc<LocaleEvent, LocaleState>
    implements LocaleBloc {}

/// A bloc that a flavor could add above the router.
class _ExtraBloc extends Bloc<int, int> {
  _ExtraBloc() : super(7);
}

class _MockAutosaveBloc extends MockBloc<AutosaveEvent, AutosaveState>
    implements AutosaveBloc {}

void main() {
  late _MockStartupBloc startup;
  late _MockLocaleBloc locale;
  late _MockAutosaveBloc autosave;

  setUpAll(() {
    registerFallbackValue(const StartupRequested());
    registerFallbackValue(const StartupInProgress());
    registerFallbackValue(const LocaleStarted());
    registerFallbackValue(const AutosaveStarted());
  });

  setUp(() {
    startup = _MockStartupBloc();
    locale = _MockLocaleBloc();
    autosave = _MockAutosaveBloc();
    when(() => locale.state).thenReturn(
      const LocaleState(locale: Locale('es'), choice: null),
    );
    when(() => autosave.state).thenReturn(const AutosaveState());
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    required List<StartupState> states,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    whenListen(
      startup,
      Stream.fromIterable(states),
      initialState: const StartupInProgress(),
    );

    await tester.pumpWidget(
      App(
        router: createRouter(hasSavedGame: FakeHasSavedGame()),
        startupBloc: startup,
        localeBloc: locale,
        autosaveBloc: autosave,
      ),
    );
    // The loading screen has an endless animation, so pumpAndSettle would
    // never finish.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('when the game is ready', () {
    testWidgets('reads the saved language, once', (tester) async {
      await pumpApp(tester, states: [const StartupReady(CatchUp.none)]);

      verify(() => locale.add(const LocaleStarted())).called(1);
    });

    testWidgets('starts the automatic saving, once', (tester) async {
      await pumpApp(tester, states: [const StartupReady(CatchUp.none)]);

      verify(() => autosave.add(const AutosaveStarted())).called(1);
    });
  });

  group('before or without a ready game', () {
    testWidgets('while it is starting neither starts', (tester) async {
      await pumpApp(tester, states: const []);

      verifyNever(() => locale.add(any()));
      verifyNever(() => autosave.add(any()));
    });

    testWidgets('when it fails neither starts: the database is not open', (
      tester,
    ) async {
      await pumpApp(
        tester,
        states: [const StartupFailed(StorageFailure('cannot open'))],
      );

      verifyNever(() => locale.add(any()));
      verifyNever(() => autosave.add(any()));
    });
  });

  group('the lifecycle of the app', () {
    testWidgets('reaches the autosave bloc', (tester) async {
      await pumpApp(tester, states: [const StartupReady(CatchUp.none)]);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);

      verify(
        () => autosave.add(const AppLifecycleChanged(AppLifecycleState.paused)),
      ).called(1);
    });
  });

  testWidgets('without autosave bloc the app has no lifecycle observer', (
    tester,
  ) async {
    await tester.pumpWidget(
      App(router: createRouter(hasSavedGame: FakeHasSavedGame())),
    );
    await tester.pumpAndSettle();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);

    verifyNever(() => autosave.add(any()));
  });

  group('what a flavor adds above the router', () {
    testWidgets('are available to every route, and can read the other blocs', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      when(() => startup.state).thenReturn(const StartupReady(CatchUp.none));
      int? seen;
      LocaleBloc? seenLocale;

      final router = createRouter(
        hasSavedGame: FakeHasSavedGame(),
        homeTestBuilder: (context) {
          seen = context.read<_ExtraBloc>().state;
          return const Text('the home');
        },
      );
      await tester.pumpWidget(
        App(
          router: router,
          startupBloc: startup,
          localeBloc: locale,
          autosaveBloc: autosave,
          aboveRouter: (child) => BlocProvider<_ExtraBloc>(
            create: (context) {
              seenLocale = context.read<LocaleBloc>();
              return _ExtraBloc();
            },
            child: child,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('the home'), findsOneWidget);
      expect(seen, 7);
      expect(seenLocale, same(locale));
    });

    testWidgets('there are none by default', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      when(() => startup.state).thenReturn(const StartupReady(CatchUp.none));
      Object? error;

      await tester.pumpWidget(
        App(
          router: createRouter(
            hasSavedGame: FakeHasSavedGame(),
            homeTestBuilder: (context) {
              try {
                context.read<_ExtraBloc>();
              } on Object catch (e) {
                error = e;
              }
              return const Text('the home');
            },
          ),
          startupBloc: startup,
          localeBloc: locale,
          autosaveBloc: autosave,
        ),
      );
      await tester.pumpAndSettle();

      expect(error, isNotNull);
    });
  });
}
