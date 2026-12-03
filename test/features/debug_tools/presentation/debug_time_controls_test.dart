import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/debug_tools/presentation/bloc/debug_menu_bloc.dart';
import 'package:querencia/features/debug_tools/presentation/widgets/debug_time_controls.dart';

class _MockDebugMenuBloc extends MockBloc<DebugMenuEvent, DebugMenuState>
    implements DebugMenuBloc {}

void main() {
  late _MockDebugMenuBloc bloc;

  setUpAll(() => registerFallbackValue(const DebugMenuEvent.daysSkipped(1)));

  setUp(() => bloc = _MockDebugMenuBloc());

  Future<void> pump(
    WidgetTester tester, {
    DebugMenuState state = const DebugMenuState(),
    Locale locale = const Locale('es'),
    double textScale = 1,
    int copies = 1,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(() => bloc.state).thenReturn(state);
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
        home: BlocProvider<DebugMenuBloc>.value(
          value: bloc,
          child: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  for (var i = 0; i < copies; i++) const DebugTimeControls(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('the texts', () {
    testWidgets('in Spanish: the speeds and the days to skip', (tester) async {
      await pump(tester);

      expect(find.text('Velocidad del tiempo'), findsOneWidget);
      for (final speed in ['×1', '×60', '×1440']) {
        expect(find.text(speed), findsOneWidget);
      }
      expect(find.text('Saltar 1 día'), findsOneWidget);
      expect(find.text('Saltar 7 días'), findsOneWidget);
      expect(find.text('Saltar 30 días'), findsOneWidget);
    });

    testWidgets('in English too', (tester) async {
      await pump(tester, locale: const Locale('en'));

      expect(find.text('Time speed'), findsOneWidget);
      expect(find.text('Skip 1 day'), findsOneWidget);
      expect(find.text('Skip 7 days'), findsOneWidget);
    });
  });

  group('the speed', () {
    for (final speed in [1, 60, 1440]) {
      testWidgets('x$speed is sent to the bloc when pressed', (tester) async {
        await pump(tester, state: DebugMenuState(speed: speed == 1 ? 60 : 1));

        await tester.tap(find.text('×$speed'));

        verify(
          () => bloc.add(DebugMenuEvent.speedSelected(speed)),
        ).called(1);
      });
    }

    testWidgets('only the speed in use is highlighted', (tester) async {
      await pump(tester, state: const DebugMenuState(speed: 60));

      expect(find.widgetWithText(FilledButton, '×60'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, '×1'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, '×1440'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, '×1'), findsNothing);
    });

    testWidgets('follows the state when it changes', (tester) async {
      whenListen(
        bloc,
        Stream.fromIterable(const [DebugMenuState(speed: 1440)]),
        initialState: const DebugMenuState(),
      );
      await pump(tester);
      when(() => bloc.state).thenReturn(const DebugMenuState(speed: 1440));
      await tester.pump();

      expect(find.widgetWithText(FilledButton, '×1440'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, '×1'), findsNothing);
    });
  });

  group('skipping days', () {
    for (final days in [1, 7, 30]) {
      testWidgets('$days days are sent to the bloc when pressed', (
        tester,
      ) async {
        await pump(tester);

        await tester.tap(
          find.text(days == 1 ? 'Saltar 1 día' : 'Saltar $days días'),
        );

        verify(
          () => bloc.add(DebugMenuEvent.daysSkipped(days)),
        ).called(1);
      });
    }
  });

  group('a failure', () {
    testWidgets('shows that something went wrong', (tester) async {
      await pump(tester, state: const DebugMenuState(failed: true));

      expect(find.text('Algo ha ido mal'), findsOneWidget);
    });

    testWidgets('shows nothing when there is none', (tester) async {
      await pump(tester);

      expect(find.text('Algo ha ido mal'), findsNothing);
    });
  });

  group('two copies of the controls (the menu and the test screen)', () {
    testWidgets('show the same speed, because they read the same bloc', (
      tester,
    ) async {
      await pump(
        tester,
        state: const DebugMenuState(speed: 60),
        copies: 2,
      );

      expect(find.widgetWithText(FilledButton, '×60'), findsNWidgets(2));
      expect(find.widgetWithText(OutlinedButton, '×1'), findsNWidgets(2));
    });

    testWidgets('both send to the same bloc', (tester) async {
      await pump(tester, copies: 2);

      await tester.tap(find.text('×60').first);
      await tester.tap(find.text('×1440').last);

      verify(() => bloc.add(const DebugMenuEvent.speedSelected(60))).called(1);
      verify(
        () => bloc.add(const DebugMenuEvent.speedSelected(1440)),
      ).called(1);
    });
  });

  group('the look', () {
    testWidgets('every button is at least 48 dp to touch', (tester) async {
      await pump(tester);

      for (final label in ['×1', '×60', '×1440', 'Saltar 1 día']) {
        final size = tester.getSize(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byWidgetPredicate(
                  (w) => w is FilledButton || w is OutlinedButton,
                ),
              )
              .first,
        );
        expect(size.height, greaterThanOrEqualTo(48), reason: label);
        expect(size.width, greaterThanOrEqualTo(48), reason: label);
      }
    });

    testWidgets('does not overflow with the text at 150 %', (tester) async {
      await pump(tester, textScale: 1.5);

      expect(tester.takeException(), isNull);
    });

    testWidgets('does not overflow in English at 150 % either', (
      tester,
    ) async {
      await pump(tester, locale: const Locale('en'), textScale: 1.5);

      expect(tester.takeException(), isNull);
    });
  });
}
