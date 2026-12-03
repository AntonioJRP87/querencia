import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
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
      await pumpApp(tester, states: [const StartupReady(CatchUp.none())]);

      verify(() => locale.add(const LocaleStarted())).called(1);
    });

    testWidgets('starts the automatic saving, once', (tester) async {
      await pumpApp(tester, states: [const StartupReady(CatchUp.none())]);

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
      await pumpApp(tester, states: [const StartupReady(CatchUp.none())]);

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
}
