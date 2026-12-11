import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/core/ui/safe_zone.dart';
import 'package:querencia/features/debug_tools/presentation/bloc/debug_menu_bloc.dart';
import 'package:querencia/features/debug_tools/presentation/pages/debug_menu_page.dart';
import 'package:querencia/features/debug_tools/presentation/widgets/debug_time_controls.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_bloc.dart';
import 'package:querencia/features/world_time/presentation/widgets/world_time_debug_section.dart';

class _MockDebugMenuBloc extends MockBloc<DebugMenuEvent, DebugMenuState>
    implements DebugMenuBloc {}

class _MockLocaleBloc extends MockBloc<LocaleEvent, LocaleState>
    implements LocaleBloc {}

class _MockWorldTimeDebugBloc
    extends MockBloc<WorldTimeDebugEvent, WorldTimeDebugState>
    implements WorldTimeDebugBloc {}

void main() {
  late _MockDebugMenuBloc bloc;
  late _MockLocaleBloc locale;
  late _MockWorldTimeDebugBloc worldTime;

  setUpAll(() => registerFallbackValue(const DebugMenuEvent.daysSkipped(1)));

  setUp(() {
    bloc = _MockDebugMenuBloc();
    locale = _MockLocaleBloc();
    worldTime = _MockWorldTimeDebugBloc();
    when(() => worldTime.state).thenReturn(const WorldTimeDebugLoading());
  });

  Future<void> pump(
    WidgetTester tester, {
    DebugMenuState state = const DebugMenuState(),
    Locale shown = const Locale('es'),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(() => bloc.state).thenReturn(state);
    when(() => locale.state).thenReturn(
      LocaleState(
        locale: shown,
        choice: AppLanguage.fromCode(shown.languageCode),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: shown,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<DebugMenuBloc>.value(value: bloc),
            BlocProvider<LocaleBloc>.value(value: locale),
            BlocProvider<WorldTimeDebugBloc>.value(value: worldTime),
          ],
          child: const DebugMenuPage(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('has the section of the world time, which opens its bloc '
      '(spec 009, RF-45)', (tester) async {
    await pump(tester);

    expect(find.byType(WorldTimeDebugSection), findsOneWidget);
    verify(() => worldTime.add(const WorldTimeDebugOpened())).called(1);
  });

  group('the texts', () {
    testWidgets('in Spanish', (tester) async {
      await pump(tester);

      expect(find.text('Menú de depuración'), findsOneWidget);
      expect(find.text('Idioma'), findsOneWidget);
      expect(find.text('Simular una ausencia de 3 días'), findsOneWidget);
      expect(find.text('Español'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
    });

    testWidgets('in English', (tester) async {
      await pump(tester, shown: const Locale('en'));

      expect(find.text('Debug menu'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Simulate an absence of 3 days'), findsOneWidget);
    });
  });

  group('the time', () {
    testWidgets('has the speed and skip controls', (tester) async {
      await pump(tester);

      expect(find.byType(DebugTimeControls), findsOneWidget);
    });
  });

  group('a simulated absence', () {
    for (final days in [1, 3, 7]) {
      testWidgets('of $days days is sent to the bloc', (tester) async {
        await pump(tester);

        final label = days == 1
            ? 'Simular una ausencia de 1 día'
            : 'Simular una ausencia de $days días';
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));

        verify(
          () => bloc.add(DebugMenuEvent.absenceSimulated(days)),
        ).called(1);
      });
    }

    testWidgets('says to close and open the app once it is done', (
      tester,
    ) async {
      await pump(tester, state: const DebugMenuState(absenceSimulated: true));

      expect(
        find.text(
          'Ausencia simulada. Cierra la app y vuelve a abrirla para verla.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('says nothing before it is done', (tester) async {
      await pump(tester);

      expect(find.textContaining('Ausencia simulada'), findsNothing);
    });

    testWidgets('a failure shows that something went wrong', (tester) async {
      await pump(tester, state: const DebugMenuState(failed: true));

      expect(find.text('Algo ha ido mal'), findsWidgets);
    });
  });

  group('the language', () {
    testWidgets('English is sent to the bloc when pressed', (tester) async {
      await pump(tester);

      await tester.ensureVisible(find.text('English'));
      await tester.tap(find.text('English'));

      verify(
        () => bloc.add(const DebugMenuEvent.languageSelected(AppLanguage.en)),
      ).called(1);
    });

    testWidgets('Spanish is sent to the bloc when pressed', (tester) async {
      await pump(tester, shown: const Locale('en'));

      await tester.ensureVisible(find.text('Español'));
      await tester.tap(find.text('Español'));

      verify(
        () => bloc.add(const DebugMenuEvent.languageSelected(AppLanguage.es)),
      ).called(1);
    });

    testWidgets('only the language in use is highlighted', (tester) async {
      await pump(tester);

      expect(find.widgetWithText(FilledButton, 'Español'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'English'), findsOneWidget);
    });

    testWidgets('the highlight follows the language of the app', (
      tester,
    ) async {
      await pump(tester, shown: const Locale('en'));

      expect(find.widgetWithText(FilledButton, 'English'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Español'), findsOneWidget);
    });
  });

  group('the look', () {
    testWidgets('stays inside the safe zone', (tester) async {
      await pump(tester);

      expect(find.byType(SafeZone), findsOneWidget);
      final title = tester.getTopLeft(find.text('Menú de depuración'));
      expect(title.dx, greaterThanOrEqualTo(32));
    });

    testWidgets('can go back', (tester) async {
      await pump(tester);

      expect(find.byType(BackButton), findsOneWidget);
    });

    testWidgets('does not overflow with the text at 150 %', (tester) async {
      await pump(
        tester,
        state: const DebugMenuState(absenceSimulated: true, failed: true),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('does not overflow in English at 150 % either', (tester) async {
      await pump(
        tester,
        shown: const Locale('en'),
        state: const DebugMenuState(absenceSimulated: true),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
    });
  });
}
