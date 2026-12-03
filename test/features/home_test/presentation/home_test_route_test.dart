import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/time/catch_up.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/home_test/presentation/bloc/home_test_bloc.dart';
import 'package:querencia/features/home_test/presentation/pages/home_test_route.dart';

import '../../../support/fake_game_clock.dart';
import '../../../support/fake_ticker.dart';

class _MockStartupBloc extends MockBloc<StartupEvent, StartupState>
    implements StartupBloc {}

void main() {
  late _MockStartupBloc startup;
  late FakeTicker ticker;
  var created = 0;

  setUpAll(() => initializeDateFormatting('es'));

  setUp(() {
    startup = _MockStartupBloc();
    ticker = FakeTicker();
    created = 0;
  });

  tearDown(() => ticker.close());

  Future<void> pumpRoute(
    WidgetTester tester,
    StartupState state, {
    WidgetBuilder? debugControlsBuilder,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = [const Locale('es')];
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();
    });

    when(() => startup.state).thenReturn(state);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<StartupBloc>.value(
          value: startup,
          child: HomeTestRoute(
            createBloc: () {
              created++;
              return HomeTestBloc(
                clock: FakeGameClock(DateTime(2026, 3, 10, 12)),
                ticker: ticker,
              );
            },
            gameBuilder: (_) => const SizedBox.expand(),
            debugControlsBuilder: debugControlsBuilder,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows what was recovered when the game started', (tester) async {
    await pumpRoute(
      tester,
      StartupReady(
        CatchUp(
          previousLastPlayedAt: DateTime(2026, 3, 10, 9, 30),
          elapsed: const Duration(hours: 2, minutes: 30),
          steps: 10,
          wasCapped: false,
          clockWentBack: false,
        ),
      ),
    );

    expect(find.text('10 pasos recuperados'), findsOneWidget);
    expect(find.text('Última vez jugada: 10/3/2026 9:30'), findsOneWidget);
  });

  testWidgets('shows the first opening when nothing was recovered', (
    tester,
  ) async {
    await pumpRoute(tester, const StartupReady(CatchUp.none));

    expect(find.text('Todavía no has jugado'), findsOneWidget);
    expect(find.text('Sin pasos que recuperar'), findsOneWidget);
  });

  testWidgets('treats a game that is not ready as a first opening', (
    tester,
  ) async {
    await pumpRoute(tester, const StartupFailed(StorageFailure('x')));

    expect(find.text('Todavía no has jugado'), findsOneWidget);
  });

  testWidgets('creates its own bloc once and starts its ticker', (
    tester,
  ) async {
    await pumpRoute(tester, const StartupReady(CatchUp.none));

    expect(created, 1);
    expect(ticker.intervals, [const Duration(seconds: 1)]);
    expect(ticker.hasListener, isTrue);
  });

  testWidgets('closes its bloc when it leaves the screen', (tester) async {
    await pumpRoute(tester, const StartupReady(CatchUp.none));

    await tester.pumpWidget(const SizedBox());
    await tester.pump();

    expect(ticker.hasListener, isFalse);
  });

  testWidgets('shows the controls of the flavor under the texts, if given', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      const StartupReady(CatchUp.none),
      debugControlsBuilder: (_) => const Text('controls of the team'),
    );

    expect(find.text('controls of the team'), findsOneWidget);
  });

  testWidgets('shows no controls when the flavor gives none', (tester) async {
    await pumpRoute(tester, const StartupReady(CatchUp.none));

    expect(find.text('controls of the team'), findsNothing);
  });
}
