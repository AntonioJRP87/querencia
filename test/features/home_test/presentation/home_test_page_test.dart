import 'package:bloc_test/bloc_test.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/core/ui/safe_zone.dart';
import 'package:querencia/features/home_test/presentation/bloc/home_test_bloc.dart';
import 'package:querencia/features/home_test/presentation/pages/home_test_page.dart';
import 'package:querencia/game/querencia_game.dart';

class _MockHomeTestBloc extends MockBloc<HomeTestEvent, HomeTestState>
    implements HomeTestBloc {}

void main() {
  late _MockHomeTestBloc bloc;

  setUpAll(() async {
    await initializeDateFormatting('es');
    await initializeDateFormatting('en');
    registerFallbackValue(const HomeTestTicked());
  });

  setUp(() => bloc = _MockHomeTestBloc());

  final now = DateTime(2026, 3, 10, 13, 5, 9);

  HomeTestState state({
    DateTime? previous,
    int steps = 0,
    bool wasCapped = false,
    bool clockWentBack = false,
    DateTime? at,
  }) => HomeTestState(
    now: at ?? now,
    previousLastPlayedAt: previous,
    steps: steps,
    wasCapped: wasCapped,
    clockWentBack: clockWentBack,
  );

  Future<void> pumpPage(
    WidgetTester tester,
    HomeTestState current, {
    Locale locale = const Locale('es'),
    double textScale = 1,
    WidgetBuilder? debugControlsBuilder,
    WidgetBuilder? gameBuilder,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(() => bloc.state).thenReturn(current);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: BlocProvider<HomeTestBloc>.value(
          value: bloc,
          child: HomeTestPage(
            gameBuilder:
                gameBuilder ??
                (_) => const SizedBox.expand(
                  key: Key('game'),
                  child: Placeholder(),
                ),
            debugControlsBuilder: debugControlsBuilder,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('the texts, in Spanish', () {
    testWidgets('the first opening says the game was never played', (
      tester,
    ) async {
      await pumpPage(tester, state());

      expect(find.text('Pantalla de prueba'), findsOneWidget);
      expect(find.text('Todavía no has jugado'), findsOneWidget);
      expect(find.textContaining('Última vez jugada'), findsNothing);
      expect(find.text('Sin pasos que recuperar'), findsOneWidget);
    });

    testWidgets('shows the game time with its seconds', (tester) async {
      await pumpPage(tester, state());

      expect(find.text('Hora de juego: 10/3/2026 13:05:09'), findsOneWidget);
    });

    testWidgets('shows the last played time and the recovered steps', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state(previous: DateTime(2026, 3, 10, 10, 45), steps: 9),
      );

      expect(find.text('Última vez jugada: 10/3/2026 10:45'), findsOneWidget);
      expect(find.text('9 pasos recuperados'), findsOneWidget);
      expect(find.text('Todavía no has jugado'), findsNothing);
    });

    testWidgets('one step is singular', (tester) async {
      await pumpPage(
        tester,
        state(previous: DateTime(2026, 3, 10, 12, 50), steps: 1),
      );

      expect(find.text('1 paso recuperado'), findsOneWidget);
    });

    testWidgets('warns of a capped absence', (tester) async {
      await pumpPage(
        tester,
        state(previous: DateTime(2025, 12), steps: 5760, wasCapped: true),
      );

      expect(
        find.text(
          'Ausencia muy larga: solo se recupera el tiempo máximo permitido',
        ),
        findsOneWidget,
      );
    });

    testWidgets('warns of a device clock that went back', (tester) async {
      await pumpPage(
        tester,
        state(previous: DateTime(2026, 3, 12), clockWentBack: true),
      );

      expect(
        find.textContaining('El reloj del dispositivo va por detrás'),
        findsOneWidget,
      );
    });

    testWidgets('says nothing about caps or clocks when nothing happened', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state(previous: DateTime(2026, 3, 10, 10), steps: 8),
      );

      expect(find.textContaining('Ausencia muy larga'), findsNothing);
      expect(find.textContaining('El reloj del dispositivo'), findsNothing);
    });
  });

  group('the texts, in English', () {
    testWidgets('the first opening', (tester) async {
      await pumpPage(tester, state(), locale: const Locale('en'));

      expect(find.text('Test screen'), findsOneWidget);
      expect(find.text('Not played yet'), findsOneWidget);
      expect(find.text('No steps to catch up'), findsOneWidget);
    });

    testWidgets('formats the times the English way', (tester) async {
      await pumpPage(
        tester,
        state(previous: DateTime(2026, 3, 10, 10, 45), steps: 3),
        locale: const Locale('en'),
      );

      expect(
        find.textContaining(RegExp(r'^Game time: 3/10/2026 1:05:09\sPM$')),
        findsOneWidget,
      );
      expect(
        find.textContaining(RegExp(r'^Last played: 3/10/2026 10:45\sAM$')),
        findsOneWidget,
      );
      expect(find.text('3 steps caught up'), findsOneWidget);
    });

    testWidgets('the warnings', (tester) async {
      await pumpPage(
        tester,
        state(
          previous: DateTime(2025, 12),
          steps: 5760,
          wasCapped: true,
          clockWentBack: true,
        ),
        locale: const Locale('en'),
      );

      expect(find.textContaining('Very long absence'), findsOneWidget);
      expect(
        find.textContaining('The device clock is behind the last played time'),
        findsOneWidget,
      );
    });
  });

  group('it changes with the state', () {
    testWidgets('the game time follows each tick', (tester) async {
      whenListen(
        bloc,
        Stream.fromIterable([
          state(at: now.add(const Duration(seconds: 1))),
          state(at: now.add(const Duration(seconds: 2))),
        ]),
        initialState: state(),
      );
      await pumpPage(tester, state());
      when(() => bloc.state).thenReturn(state());
      await tester.pump();

      expect(find.text('Hora de juego: 10/3/2026 13:05:11'), findsOneWidget);
    });
  });

  group('the look', () {
    testWidgets('uses the theme: title of 20 sp on a paper background', (
      tester,
    ) async {
      await pumpPage(tester, state());

      final title = tester.widget<Text>(find.text('Pantalla de prueba'));
      expect(title.style!.fontSize, 20);
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor ??
            AppTheme.light.scaffoldBackgroundColor,
        AppColors.paper,
      );
    });

    testWidgets('stays inside the safe zone', (tester) async {
      await pumpPage(tester, state());

      expect(find.byType(SafeZone), findsOneWidget);
      final texts = tester.getTopLeft(find.text('Pantalla de prueba'));
      expect(texts.dx, greaterThanOrEqualTo(32));
      final game = tester.getRect(find.byKey(const Key('game')));
      expect(game.left, greaterThanOrEqualTo(32));
      expect(game.top, greaterThanOrEqualTo(8));
      expect(game.bottom, lessThanOrEqualTo(360 - 8));
    });

    testWidgets('does not overflow with the text at 150 % and every message', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state(
          previous: DateTime(2025, 12, 1, 10, 45),
          steps: 5760,
          wasCapped: true,
          clockWentBack: true,
        ),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Pantalla de prueba'), findsOneWidget);
    });

    testWidgets('does not overflow in English at 150 % either', (tester) async {
      await pumpPage(
        tester,
        state(
          previous: DateTime(2025, 12, 1, 10, 45),
          steps: 5760,
          wasCapped: true,
          clockWentBack: true,
        ),
        locale: const Locale('en'),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('the game', () {
    testWidgets('is shown next to the texts', (tester) async {
      await pumpPage(tester, state());

      final game = tester.getRect(find.byKey(const Key('game')));
      final title = tester.getRect(find.text('Pantalla de prueba'));
      expect(game.right, lessThanOrEqualTo(title.left));
    });

    testWidgets('is the Flame game unless another is given', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      when(() => bloc.state).thenReturn(state());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<HomeTestBloc>.value(
            value: bloc,
            child: const HomeTestPage(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(GameWidget<QuerenciaGame>), findsOneWidget);
    });
  });

  group('the debug controls', () {
    testWidgets('are not there by default', (tester) async {
      await pumpPage(tester, state());

      expect(find.byKey(const Key('debug')), findsNothing);
    });

    testWidgets('are shown when the page is given a builder for them', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state(),
        debugControlsBuilder: (_) => const SizedBox(key: Key('debug')),
      );

      expect(find.byKey(const Key('debug')), findsOneWidget);
    });
  });
}
