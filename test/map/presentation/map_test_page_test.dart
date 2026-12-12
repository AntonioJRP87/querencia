import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/presentation/bloc/map_test_bloc.dart';
import 'package:querencia/features/map/presentation/pages/map_test_page.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_bloc.dart';

import '../../support/world_time_inputs_fixture.dart';

class _MockMapTestBloc extends MockBloc<MapTestEvent, MapTestState>
    implements MapTestBloc {}

void main() {
  late _MockMapTestBloc bloc;

  const map = WorldMap(
    fileName: 'mapa_prueba.tmx',
    widthInTiles: 12,
    heightInTiles: 12,
    rules: MapRules(
      tileWidth: 128,
      tileHeight: 64,
      renderScale: 2,
      testObjectBaseTiles: 0.5,
      cameraMarginTiles: 2,
      cameraMarginVerticalTiles: 2,
    ),
    objects: [],
    collisions: [],
  );
  const invalid = DesignDataFailure([
    DesignDataIssue(
      file: 'mapa_prueba.tmx',
      path: 'layer "colisiones"',
      reason: 'is required',
    ),
    DesignDataIssue(
      file: 'mapa_prueba.tmx',
      path: 'image "casa.png"',
      reason: 'does not exist',
    ),
    DesignDataIssue(file: 'map_rules.json', path: '', reason: 'is empty'),
  ]);

  setUp(() => bloc = _MockMapTestBloc());

  Future<void> pumpPage(
    WidgetTester tester,
    MapTestState state, {
    Locale locale = const Locale('es'),
    double textScale = 1,
    bool showTechnicalDetails = true,
    bool withDebug = false,
    VoidCallback? onBack,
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
        home: BlocProvider<MapTestBloc>.value(
          value: bloc,
          child: MapTestPage(
            showTechnicalDetails: showTechnicalDetails,
            gameBuilder: (context, map) =>
                Center(child: Text('GAME ${map.fileName}')),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('MapTestPage while loading', () {
    testWidgets('shows the indicator and the text in Spanish', (tester) async {
      await pumpPage(tester, const MapTestState.loading());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Cargando el mapa…'), findsOneWidget);
      expect(find.textContaining('GAME'), findsNothing);
    });

    testWidgets('shows the text in English', (tester) async {
      await pumpPage(
        tester,
        const MapTestState.loading(),
        locale: const Locale('en'),
      );

      expect(find.text('Loading the map…'), findsOneWidget);
    });
  });

  group('MapTestPage when the map is ready', () {
    testWidgets('shows the game built from the map, and a way back', (
      tester,
    ) async {
      await pumpPage(tester, const MapTestState.ready(map));

      expect(find.text('GAME mapa_prueba.tmx'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('in dev it has the button to the debug menu, beside the way '
        'back (spec 009)', (tester) async {
      await pumpPage(tester, const MapTestState.ready(map), withDebug: true);
      expect(find.text('Depuración'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
    });

    testWidgets('without the bloc of the menu (prod) there is no button', (
      tester,
    ) async {
      await pumpPage(tester, const MapTestState.ready(map));
      expect(find.text('Depuración'), findsNothing);
    });

    testWidgets('the arrow goes back', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      when(() => bloc.state).thenReturn(const MapTestState.ready(map));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BlocProvider<MapTestBloc>.value(
                    value: bloc,
                    child: MapTestPage(
                      showTechnicalDetails: true,
                      gameBuilder: (context, map) => const Text('GAME'),
                    ),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('GAME'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('GAME'), findsNothing);
      expect(find.text('open'), findsOneWidget);
    });
  });

  group('MapTestPage when the map fails', () {
    testWidgets('dev: lists every issue, in Spanish', (tester) async {
      await pumpPage(tester, const MapTestState.failed(invalid));

      expect(find.text('El mapa no es válido'), findsOneWidget);
      expect(
        find.text(
          'Estos archivos del mapa tienen errores. Corrígelos y vuelve a '
          'abrir el mapa.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('mapa_prueba.tmx · layer "colisiones" · is required'),
        findsOneWidget,
      );
      expect(
        find.text('mapa_prueba.tmx · image "casa.png" · does not exist'),
        findsOneWidget,
      );
      expect(
        find.text('map_rules.json · (whole file) · is empty'),
        findsNothing,
      );
      expect(
        find.text('map_rules.json · (todo el archivo) · is empty'),
        findsOneWidget,
      );
    });

    testWidgets('dev: lists every issue, in English', (tester) async {
      await pumpPage(
        tester,
        const MapTestState.failed(invalid),
        locale: const Locale('en'),
      );

      expect(find.text('The map is not valid'), findsOneWidget);
      expect(
        find.text(
          'These map files have errors. Fix them and open the map '
          'again.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('mapa_prueba.tmx · layer "colisiones" · is required'),
        findsOneWidget,
      );
      expect(
        find.text('map_rules.json · (whole file) · is empty'),
        findsOneWidget,
      );
    });

    testWidgets('prod: generic message with no details', (tester) async {
      await pumpPage(
        tester,
        const MapTestState.failed(invalid),
        showTechnicalDetails: false,
      );

      expect(find.text('Algo ha ido mal'), findsOneWidget);
      expect(find.textContaining('mapa_prueba.tmx'), findsNothing);
      expect(find.text('El mapa no es válido'), findsNothing);
    });

    testWidgets('a failure of another kind is generic in dev too', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const MapTestState.failed(UnexpectedFailure('boom')),
      );

      expect(find.text('Algo ha ido mal'), findsOneWidget);
      expect(find.textContaining('boom'), findsNothing);
    });

    for (final locale in ['es', 'en']) {
      testWidgets('does not overflow at 150 % ($locale)', (tester) async {
        await pumpPage(
          tester,
          const MapTestState.failed(invalid),
          locale: Locale(locale),
          textScale: 1.5,
        );

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('loading does not overflow at 150 %', (tester) async {
      await pumpPage(tester, const MapTestState.loading(), textScale: 1.5);

      expect(tester.takeException(), isNull);
    });
  });
}
