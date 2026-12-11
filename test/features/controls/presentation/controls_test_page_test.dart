import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_failure.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_bloc.dart';
import 'package:querencia/features/controls/presentation/pages/controls_test_page.dart';
import 'package:querencia/features/controls/presentation/widgets/joystick_side_switch.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_bloc.dart';

import '../../../support/controls_game_harness.dart';
import '../../../support/world_time_inputs_fixture.dart';

class _MockControlsTestBloc
    extends MockBloc<ControlsTestEvent, ControlsTestState>
    implements ControlsTestBloc {}

void main() {
  late _MockControlsTestBloc bloc;

  const invalid = DesignDataFailure([
    DesignDataIssue(
      file: 'controls_rules.json',
      path: 'runTiltThreshold',
      reason: 'is required',
    ),
    DesignDataIssue(file: 'camera_rules.json', path: '', reason: 'is empty'),
  ]);

  setUpAll(
    () => registerFallbackValue(const JoystickSideChanged(JoystickSide.left)),
  );
  setUp(() => bloc = _MockControlsTestBloc());

  Future<void> pumpPage(
    WidgetTester tester,
    ControlsTestState state, {
    Locale locale = const Locale('es'),
    double textScale = 1,
    bool showTechnicalDetails = true,
    bool withDebug = false,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(() => bloc.state).thenReturn(state);
    final debugBloc = MockWorldTimeDebugBloc();
    when(() => debugBloc.state).thenReturn(const WorldTimeDebugLoading());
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
          child: withDebug
              ? BlocProvider<WorldTimeDebugBloc>.value(
                  value: debugBloc,
                  child: child,
                )
              : child!,
        ),
        home: BlocProvider<ControlsTestBloc>.value(
          value: bloc,
          child: ControlsTestPage(
            showTechnicalDetails: showTechnicalDetails,
            gameBuilder: (context, setup, side) => Center(
              child: Text('GAME ${setup.map.fileName} ${side.name}'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('ControlsTestPage while loading', () {
    testWidgets('shows the indicator and the text', (tester) async {
      await pumpPage(tester, const ControlsTestState.loading());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Cargando el mapa…'), findsOneWidget);
      expect(find.textContaining('GAME'), findsNothing);
    });

    testWidgets('says nothing about the time while it is quick', (
      tester,
    ) async {
      await pumpPage(tester, const ControlsTestState.loading());

      expect(find.textContaining('tarda'), findsNothing);
    });

    testWidgets('says that it takes long when it does', (tester) async {
      await pumpPage(tester, const ControlsTestState.loading(slow: true));

      expect(find.textContaining('La carga tarda'), findsOneWidget);
      expect(find.textContaining('2 s'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('says it in English too, and does not overflow at 150 %', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const ControlsTestState.loading(slow: true),
        locale: const Locale('en'),
        textScale: 1.5,
      );

      expect(find.textContaining('Loading takes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not overflow at 150 %', (tester) async {
      await pumpPage(
        tester,
        const ControlsTestState.loading(),
        textScale: 1.5,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('ControlsTestPage when ready', () {
    Future<ControlsTestState> readyState(WidgetTester tester) async {
      final harness = await tester.runAsync(ControlsGameHarness.load);
      return ControlsTestState.ready(harness!.setup, JoystickSide.right);
    }

    testWidgets('shows the game with the side, a way back and the switch', (
      tester,
    ) async {
      await pumpPage(tester, await readyState(tester));

      expect(find.textContaining('GAME'), findsOneWidget);
      expect(find.textContaining('right'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      expect(find.byType(JoystickSideSwitch), findsOneWidget);
    });

    testWidgets('in dev it has the button to the debug menu, beside the way '
        'back (spec 009)', (tester) async {
      final ready = await readyState(tester);
      await pumpPage(tester, ready, withDebug: true);
      expect(find.text('Depuración'), findsOneWidget);

      await pumpPage(tester, ready);
      expect(find.text('Depuración'), findsNothing);
    });

    testWidgets('the switch sends the new side to the bloc', (tester) async {
      await pumpPage(tester, await readyState(tester));

      await tester.tap(find.text('Izquierda'));
      await tester.pump();

      verify(
        () => bloc.add(const JoystickSideChanged(JoystickSide.left)),
      ).called(1);
    });

    for (final locale in ['es', 'en']) {
      testWidgets('does not overflow at 150 % ($locale)', (tester) async {
        await pumpPage(
          tester,
          await readyState(tester),
          locale: Locale(locale),
          textScale: 1.5,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });

  group('ControlsTestPage when it fails', () {
    testWidgets('dev: lists every issue', (tester) async {
      await pumpPage(tester, const ControlsTestState.failed(invalid));

      expect(
        find.text('controls_rules.json · runTiltThreshold · is required'),
        findsOneWidget,
      );
      expect(
        find.text('camera_rules.json · (todo el archivo) · is empty'),
        findsOneWidget,
      );
    });

    testWidgets('prod: generic message with no details', (tester) async {
      await pumpPage(
        tester,
        const ControlsTestState.failed(invalid),
        showTechnicalDetails: false,
      );

      expect(find.text('Algo ha ido mal'), findsOneWidget);
      expect(find.textContaining('controls_rules.json'), findsNothing);
    });

    const badArt = AnimalArtFailure(
      AnimalArtProblem.missingFile,
      'border-collie',
      'border-collie_body_01.png is missing',
    );

    testWidgets('dev: the art that is not right is named, with its detail', (
      tester,
    ) async {
      await pumpPage(tester, const ControlsTestState.failed(badArt));

      expect(find.text('El arte no es válido'), findsOneWidget);
      expect(find.textContaining('border-collie'), findsWidgets);
      expect(
        find.text('border-collie_body_01.png is missing'),
        findsOneWidget,
      );
    });

    testWidgets('dev: the same in English', (tester) async {
      await pumpPage(
        tester,
        const ControlsTestState.failed(badArt),
        locale: const Locale('en'),
      );

      expect(find.text('The art is not valid'), findsOneWidget);
      expect(find.textContaining('border-collie'), findsWidgets);
    });

    testWidgets('prod: the art that is not right is a generic error', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const ControlsTestState.failed(badArt),
        showTechnicalDetails: false,
      );

      expect(find.text('Algo ha ido mal'), findsOneWidget);
      expect(find.textContaining('border-collie'), findsNothing);
    });

    testWidgets('another kind of failure is generic', (tester) async {
      await pumpPage(
        tester,
        const ControlsTestState.failed(UnexpectedFailure('boom')),
      );

      expect(find.text('Algo ha ido mal'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
    });
  });
}
