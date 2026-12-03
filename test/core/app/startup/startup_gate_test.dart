import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/app/app.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/router/app_router.dart';
import 'package:querencia/core/time/catch_up.dart';
import '../../../support/fake_has_saved_game.dart';

class _MockStartupBloc extends MockBloc<StartupEvent, StartupState>
    implements StartupBloc {}

void main() {
  late _MockStartupBloc bloc;

  setUpAll(() {
    registerFallbackValue(const StartupRequested());
    registerFallbackValue(const StartupInProgress());
  });

  setUp(() => bloc = _MockStartupBloc());

  Future<void> pumpApp(
    WidgetTester tester,
    StartupState state, {
    Locale device = const Locale('es'),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    tester.platformDispatcher
      ..localesTestValue = [device]
      ..textScaleFactorTestValue = textScale;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();
    });

    when(() => bloc.state).thenReturn(state);
    await tester.pumpWidget(
      App(
        router: createRouter(hasSavedGame: FakeHasSavedGame()),
        startupBloc: bloc,
      ),
    );
    await tester.pump();
  }

  group('while the game starts', () {
    testWidgets('shows the loading screen in Spanish', (tester) async {
      await pumpApp(tester, const StartupInProgress());

      expect(find.text('Cargando…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows the loading screen in English', (tester) async {
      await pumpApp(
        tester,
        const StartupInProgress(),
        device: const Locale('en'),
      );

      expect(find.text('Loading…'), findsOneWidget);
    });

    testWidgets('the game itself is not shown yet', (tester) async {
      await pumpApp(tester, const StartupInProgress());

      expect(find.text('Próximamente'), findsNothing);
    });
  });

  group('when the game is ready', () {
    testWidgets('shows the game and no loading or error', (tester) async {
      await pumpApp(tester, const StartupReady(CatchUp.none()));
      await tester.pumpAndSettle();

      expect(find.text('Próximamente'), findsOneWidget);
      expect(find.text('Cargando…'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('when the game cannot start', () {
    for (final failure in <Failure>[
      const StorageFailure('cannot open'),
      const MigrationFailure('newer database'),
    ]) {
      testWidgets(
        '${failure.runtimeType}: tells the data is safe, in Spanish',
        (
          tester,
        ) async {
          await pumpApp(tester, StartupFailed(failure));

          expect(find.text('No se puede abrir tu partida'), findsOneWidget);
          expect(find.textContaining('no se han modificado'), findsOneWidget);
          expect(find.text('Próximamente'), findsNothing);
        },
      );

      testWidgets(
        '${failure.runtimeType}: tells the data is safe, in English',
        (
          tester,
        ) async {
          await pumpApp(
            tester,
            StartupFailed(failure),
            device: const Locale('en'),
          );

          expect(find.text('Your game cannot be opened'), findsOneWidget);
          expect(find.textContaining('has not been changed'), findsOneWidget);
        },
      );
    }

    testWidgets('an unexpected failure shows the generic error', (
      tester,
    ) async {
      await pumpApp(tester, const StartupFailed(UnexpectedFailure('boom')));

      expect(find.text('Algo ha ido mal'), findsOneWidget);
      expect(find.text('No se puede abrir tu partida'), findsNothing);
    });

    testWidgets('the error is shown in English too', (tester) async {
      await pumpApp(
        tester,
        const StartupFailed(UnexpectedFailure('boom')),
        device: const Locale('en'),
      );

      expect(find.text('Something went wrong'), findsOneWidget);
    });

    testWidgets('never offers to delete or recreate the game', (tester) async {
      await pumpApp(tester, const StartupFailed(StorageFailure('x')));

      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('does not overflow with the text at 150 %', (tester) async {
      await pumpApp(
        tester,
        const StartupFailed(StorageFailure('cannot open')),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('No se puede abrir tu partida'), findsOneWidget);
    });
  });

  group('while loading', () {
    testWidgets('does not overflow with the text at 150 %', (tester) async {
      await pumpApp(tester, const StartupInProgress(), textScale: 1.5);

      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('goes from loading to the game when the state changes', (
    tester,
  ) async {
    whenListen(
      bloc,
      Stream.fromIterable(const <StartupState>[StartupReady(CatchUp.none())]),
      initialState: const StartupInProgress(),
    );
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = [const Locale('es')];
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();
    });

    await tester.pumpWidget(
      App(
        router: createRouter(hasSavedGame: FakeHasSavedGame()),
        startupBloc: bloc,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Próximamente'), findsOneWidget);
    expect(find.text('Cargando…'), findsNothing);
  });
}
