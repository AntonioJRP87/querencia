import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_theme.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/services/season_calendar.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_bloc.dart';
import 'package:querencia/features/world_time/presentation/widgets/world_time_debug_section.dart';

class _MockWorldTimeDebugBloc
    extends MockBloc<WorldTimeDebugEvent, WorldTimeDebugState>
    implements WorldTimeDebugBloc {}

/// The section of the world time of the debug menu (spec 009, RF-45 to
/// RF-47 and RF-49).
void main() {
  late _MockWorldTimeDebugBloc bloc;

  setUpAll(() => registerFallbackValue(const WorldTimeDebugOpened()));

  setUp(() => bloc = _MockWorldTimeDebugBloc());

  WorldTimeDebugReady ready({
    String? region = 'AR',
    HemispherePreference? preference = HemispherePreference.south,
    WeatherDay? day,
    bool resolved = true,
    WorldOverrides overrides = WorldOverrides.none,
    bool failed = false,
  }) => WorldTimeDebugReady(
    info: HemisphereInfo(
      preference: preference,
      effective: Hemisphere.south,
      regionCode: region,
    ),
    timeZone: 'ART',
    todayDay: day,
    isResolved: resolved,
    conditions: const WorldTimeDebugConditions(
      season: SeasonBounds(
        season: Season.winter,
        first: LocalDate(2027, 6, 21),
        last: LocalDate(2027, 9, 22),
      ),
      sunriseMinute: 7 * 60 + 30,
      sunsetMinute: 20 * 60 + 15,
      phase: LightPhase.dusk,
    ),
    overrides: overrides,
    failed: failed,
  );

  final changing = WeatherDay(
    date: const LocalDate(2027, 7, 10),
    season: Season.winter,
    morning: Weather.sunny,
    afternoon: Weather.rain,
    changeMinute: 14 * 60 + 5,
  );

  Future<void> pump(
    WidgetTester tester,
    WorldTimeDebugState state, {
    Locale locale = const Locale('es'),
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
        home: Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider<WorldTimeDebugBloc>.value(
              value: bloc,
              child: const WorldTimeDebugSection(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final button = find.text(text).first;
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }

  testWidgets('shows a progress indicator while it is read', (tester) async {
    await pump(tester, const WorldTimeDebugLoading());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Tiempo del mundo'), findsOneWidget);
  });

  testWidgets('in Spanish, with the hours in 24 hours (RF-45, RF-49)', (
    tester,
  ) async {
    await pump(tester, ready(day: changing));

    expect(find.text('Tiempo del mundo'), findsOneWidget);
    expect(find.text('Hemisferio: Sur · efectivo: Sur'), findsOneWidget);
    expect(find.text('Región: AR · zona horaria: ART'), findsOneWidget);
    expect(find.text('Invierno: del 21/6/2027 al 22/9/2027'), findsOneWidget);
    expect(find.text('Amanece 7:30 · Anochece 20:15'), findsOneWidget);
    expect(find.text('Luz: Atardecer'), findsOneWidget);
    expect(find.text('Clima de la mañana: Soleado'), findsOneWidget);
    expect(find.text('A las 14:05 cambia a Lluvia'), findsOneWidget);
    expect(find.text('Día resuelto'), findsOneWidget);
  });

  testWidgets('in English', (tester) async {
    await pump(tester, ready(day: changing), locale: const Locale('en'));

    expect(find.text('World time'), findsOneWidget);
    expect(find.text('Hemisphere: South · in use: South'), findsOneWidget);
    expect(find.text('Winter: from 6/21/2027 to 9/22/2027'), findsOneWidget);
    // English puts a narrow space before AM and PM.
    expect(
      find.text('Sunrise 7:30\u202fAM · Sunset 8:15\u202fPM'),
      findsOneWidget,
    );
    expect(find.text('At 2:05\u202fPM it changes to Rain'), findsOneWidget);
    expect(find.text('Day resolved'), findsOneWidget);
  });

  testWidgets('without region a dash; without a saved preference, '
      'automatic', (tester) async {
    await pump(tester, ready(region: null, preference: null));

    expect(find.text('Región: — · zona horaria: ART'), findsOneWidget);
    expect(find.text('Hemisferio: Automático · efectivo: Sur'), findsOneWidget);
  });

  testWidgets('a day without a change', (tester) async {
    await pump(
      tester,
      ready(
        day: WeatherDay(
          date: const LocalDate(2027, 7, 10),
          season: Season.winter,
          morning: Weather.fog,
        ),
      ),
    );
    expect(find.text('Clima de la mañana: Niebla'), findsOneWidget);
    expect(find.text('Hoy no cambia el clima'), findsOneWidget);
  });

  testWidgets('a day that could not be had is not resolved and has no '
      'weather', (tester) async {
    await pump(tester, ready(resolved: false));
    expect(find.text('Día sin resolver'), findsOneWidget);
    expect(find.textContaining('Clima de la mañana'), findsNothing);
  });

  testWidgets('a change that could not be saved says so', (tester) async {
    await pump(tester, ready(failed: true));
    expect(find.text('Algo ha ido mal'), findsOneWidget);
  });

  testWidgets('opens the bloc and refreshes it every second while it is '
      'shown', (tester) async {
    await pump(tester, ready());
    verify(() => bloc.add(const WorldTimeDebugOpened())).called(1);

    await tester.pump(const Duration(seconds: 3));
    verify(() => bloc.add(const WorldTimeDebugRefreshed())).called(3);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    verifyNever(() => bloc.add(const WorldTimeDebugRefreshed()));
  });

  testWidgets('the buttons send their events (RF-46, RF-47)', (tester) async {
    await pump(tester, ready());

    await tap(tester, 'Norte');
    verify(
      () => bloc.add(
        const HemispherePreferenceSelected(HemispherePreference.north),
      ),
    ).called(1);
    await tap(tester, 'Automático');
    verify(
      () => bloc.add(
        const HemispherePreferenceSelected(HemispherePreference.automatic),
      ),
    ).called(1);
    await tap(tester, 'Tormenta');
    verify(() => bloc.add(const WeatherForced(Weather.storm))).called(1);
    await tap(tester, 'Otoño');
    verify(() => bloc.add(const SeasonForced(Season.autumn))).called(1);

    await tap(tester, 'Sin forzar');
    verify(() => bloc.add(const WeatherForced(null))).called(1);
    final unforceSeason = find.text('Sin forzar').last;
    await tester.ensureVisible(unforceSeason);
    await tester.tap(unforceSeason);
    await tester.pump();
    verify(() => bloc.add(const SeasonForced(null))).called(1);
  });

  testWidgets('the choices in use are filled', (tester) async {
    await pump(
      tester,
      ready(
        overrides: const WorldOverrides(
          weather: Weather.snow,
          season: Season.summer,
        ),
      ),
    );

    bool filled(String text) => find
        .ancestor(of: find.text(text), matching: find.byType(FilledButton))
        .evaluate()
        .isNotEmpty;
    expect(filled('Sur'), isTrue);
    expect(filled('Norte'), isFalse);
    expect(filled('Nieve'), isTrue);
    expect(filled('Verano'), isTrue);
    expect(filled('Sin forzar'), isFalse);
  });
}
