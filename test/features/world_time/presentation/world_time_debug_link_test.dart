import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/router/route_names.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/services/season_calendar.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_bloc.dart';
import 'package:querencia/features/world_time/presentation/widgets/world_time_debug_link.dart';

class _MockWorldTimeDebugBloc
    extends MockBloc<WorldTimeDebugEvent, WorldTimeDebugState>
    implements WorldTimeDebugBloc {}

class _SpyTarget implements WorldTimeDebugTarget {
  final overrides = <WorldOverrides>[];
  final hemispheres = <Hemisphere>[];

  @override
  void setWorldOverrides(WorldOverrides value) => overrides.add(value);

  @override
  void setHemisphere(Hemisphere value) => hemispheres.add(value);
}

/// What links a map with the world time of the debug menu (spec 009, RF-8,
/// RF-47): what is forced and the hemisphere go to the game, and a button
/// opens the menu above the map. Without the bloc (prod) neither exists.
void main() {
  late _MockWorldTimeDebugBloc bloc;
  late _SpyTarget game;

  WorldTimeDebugReady ready({
    Hemisphere effective = Hemisphere.north,
    WorldOverrides overrides = WorldOverrides.none,
    LightPhase phase = LightPhase.day,
  }) => WorldTimeDebugReady(
    info: HemisphereInfo(
      preference: null,
      effective: effective,
      regionCode: 'ES',
    ),
    timeZone: 'CET',
    todayDay: null,
    isResolved: false,
    conditions: WorldTimeDebugConditions(
      season: const SeasonBounds(
        season: Season.summer,
        first: LocalDate(2027, 6, 21),
        last: LocalDate(2027, 9, 22),
      ),
      sunriseMinute: 420,
      sunsetMinute: 1200,
      phase: phase,
    ),
    overrides: overrides,
  );

  setUp(() {
    bloc = _MockWorldTimeDebugBloc();
    game = _SpyTarget();
  });

  Widget app(Widget child, {bool withBloc = true}) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('es'),
    home: Scaffold(
      body: withBloc
          ? BlocProvider<WorldTimeDebugBloc>.value(value: bloc, child: child)
          : child,
    ),
  );

  group('WorldTimeDebugLink', () {
    testWidgets('gives the game what the menu has when the map opens', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(
        ready(
          effective: Hemisphere.south,
          overrides: const WorldOverrides(weather: Weather.rain),
        ),
      );
      await tester.pumpWidget(
        app(WorldTimeDebugLink(game: game, child: const SizedBox())),
      );

      expect(game.overrides, [const WorldOverrides(weather: Weather.rain)]);
      expect(game.hemispheres, [Hemisphere.south]);
    });

    testWidgets('gives the game what is forced and the hemisphere when they '
        'change, not every second', (tester) async {
      whenListen(
        bloc,
        Stream.fromIterable([
          ready(phase: LightPhase.dusk),
          ready(overrides: const WorldOverrides(season: Season.winter)),
          ready(
            effective: Hemisphere.south,
            overrides: const WorldOverrides(season: Season.winter),
          ),
        ]),
        initialState: ready(),
      );
      await tester.pumpWidget(
        app(WorldTimeDebugLink(game: game, child: const SizedBox())),
      );
      await tester.pump();

      expect(game.overrides, [
        WorldOverrides.none,
        const WorldOverrides(season: Season.winter),
        const WorldOverrides(season: Season.winter),
      ]);
      expect(game.hemispheres, [
        Hemisphere.north,
        Hemisphere.north,
        Hemisphere.south,
      ]);
    });

    testWidgets('before the menu has read the world time it gives nothing', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(const WorldTimeDebugLoading());
      await tester.pumpWidget(
        app(WorldTimeDebugLink(game: game, child: const SizedBox())),
      );
      expect(game.overrides, isEmpty);
      expect(game.hemispheres, isEmpty);
    });

    testWidgets('without the bloc (prod) it only shows the map', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          WorldTimeDebugLink(game: game, child: const Text('map')),
          withBloc: false,
        ),
      );
      expect(find.text('map'), findsOneWidget);
      expect(game.overrides, isEmpty);
    });
  });

  group('WorldTimeDebugButton', () {
    testWidgets('opens the debug menu above the map', (tester) async {
      when(() => bloc.state).thenReturn(const WorldTimeDebugLoading());
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: BlocProvider<WorldTimeDebugBloc>.value(
                value: bloc,
                child: const Column(
                  children: [Text('map'), WorldTimeDebugButton()],
                ),
              ),
            ),
          ),
          GoRoute(
            path: RoutePaths.debug,
            builder: (context, state) => const Text('menu'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('es'),
        ),
      );

      await tester.tap(find.text('Depuración'));
      await tester.pumpAndSettle();
      expect(find.text('menu'), findsOneWidget);
      // The map stays below, mounted.
      expect(find.text('map', skipOffstage: false), findsOneWidget);
    });

    testWidgets('without the bloc (prod) there is no button', (tester) async {
      await tester.pumpWidget(
        app(const WorldTimeDebugButton(), withBloc: false),
      );
      expect(find.text('Depuración'), findsNothing);
    });
  });
}
