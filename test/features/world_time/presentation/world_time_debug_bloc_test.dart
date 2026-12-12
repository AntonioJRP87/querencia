import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/services/season_calendar.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/save_hemisphere_preference.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_bloc.dart';

import '../../../support/fake_app_logger.dart';
import '../../../support/fake_game_clock.dart';

class _MockGetHemisphere extends Mock implements GetHemisphere {}

class _MockSaveHemispherePreference extends Mock
    implements SaveHemispherePreference {}

class _MockGetDisplayedWeatherDays extends Mock
    implements GetDisplayedWeatherDays {}

/// The section of the world time of the debug menu (spec 009, RF-45 to
/// RF-48). The rules are the ones by default: the sun rises at 07:00 and
/// sets at 20:00 in every season.
void main() {
  late _MockGetHemisphere getHemisphere;
  late _MockSaveHemispherePreference save;
  late _MockGetDisplayedWeatherDays getDays;
  late FakeGameClock clock;
  late FakeAppLogger logger;

  const north = HemisphereInfo(
    preference: null,
    effective: Hemisphere.north,
    regionCode: 'ES',
  );
  const south = HemisphereInfo(
    preference: HemispherePreference.south,
    effective: Hemisphere.south,
    regionCode: 'ES',
  );
  final today = WeatherDay(
    date: const LocalDate(2027, 7, 10),
    season: Season.summer,
    morning: Weather.sunny,
    afternoon: Weather.rain,
    changeMinute: 900,
  );
  final tomorrow = WeatherDay(
    date: const LocalDate(2027, 7, 11),
    season: Season.summer,
    morning: Weather.cloudy,
  );
  const summer = SeasonBounds(
    season: Season.summer,
    first: LocalDate(2027, 6, 21),
    last: LocalDate(2027, 9, 22),
  );
  const winterSouth = SeasonBounds(
    season: Season.winter,
    first: LocalDate(2027, 6, 21),
    last: LocalDate(2027, 9, 22),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(HemispherePreference.automatic);
  });

  setUp(() {
    getHemisphere = _MockGetHemisphere();
    save = _MockSaveHemispherePreference();
    getDays = _MockGetDisplayedWeatherDays();
    clock = FakeGameClock(DateTime(2027, 7, 10, 12));
    logger = FakeAppLogger();
    when(() => getHemisphere(any())).thenAnswer((_) async => right(north));
    when(() => getDays(any())).thenAnswer(
      (_) async => right(DisplayedWeatherDays(today: today, previous: null)),
    );
  });

  WorldTimeDebugBloc build() => WorldTimeDebugBloc(
    getHemisphere: getHemisphere,
    saveHemispherePreference: save,
    getDisplayedWeatherDays: getDays,
    rules: WorldTimeDefaults.rules,
    clock: clock,
    logger: logger,
  );

  WorldTimeDebugReady ready({
    HemisphereInfo info = north,
    WeatherDay? day,
    bool isResolved = true,
    SeasonBounds season = summer,
    LightPhase phase = LightPhase.day,
    WorldOverrides overrides = WorldOverrides.none,
    bool failed = false,
  }) => WorldTimeDebugReady(
    info: info,
    timeZone: clock.now().timeZoneName,
    todayDay: day ?? today,
    isResolved: isResolved,
    conditions: WorldTimeDebugConditions(
      season: season,
      sunriseMinute: 7 * 60,
      sunsetMinute: 20 * 60,
      phase: phase,
    ),
    overrides: overrides,
    failed: failed,
  );

  test('starts loading', () {
    final bloc = build();
    addTearDown(bloc.close);
    expect(bloc.state, const WorldTimeDebugLoading());
  });

  blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
    'opening shows the hemisphere, the region, the time zone, the season, '
    'the sun, the phase and the resolved day (RF-45)',
    build: build,
    act: (bloc) => bloc.add(const WorldTimeDebugOpened()),
    expect: () => [ready()],
  );

  blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
    'a day that cannot be had is shown as not resolved, and logged',
    setUp: () => when(
      () => getDays(any()),
    ).thenAnswer((_) async => left(const StorageFailure('broken'))),
    build: build,
    act: (bloc) => bloc.add(const WorldTimeDebugOpened()),
    expect: () => [
      WorldTimeDebugReady(
        info: north,
        timeZone: clock.now().timeZoneName,
        todayDay: null,
        isResolved: false,
        conditions: const WorldTimeDebugConditions(
          season: summer,
          sunriseMinute: 7 * 60,
          sunsetMinute: 20 * 60,
          phase: LightPhase.day,
        ),
        overrides: WorldOverrides.none,
      ),
    ],
    verify: (_) => expect(logger.errors.single.message, contains('broken')),
  );

  blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
    'a hemisphere that cannot be read is shown as north without region, '
    'and logged (RF-9)',
    setUp: () => when(
      () => getHemisphere(any()),
    ).thenAnswer((_) async => left(const StorageFailure('unreadable'))),
    build: build,
    act: (bloc) => bloc.add(const WorldTimeDebugOpened()),
    expect: () => [
      ready(
        info: const HemisphereInfo(
          preference: null,
          effective: Hemisphere.north,
          regionCode: null,
        ),
      ),
    ],
    verify: (_) => expect(logger.errors.single.message, contains('unreadable')),
  );

  blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
    'a hemisphere that cannot be read again after saving keeps the one shown',
    build: build,
    act: (bloc) async {
      bloc.add(const WorldTimeDebugOpened());
      await Future<void>.delayed(Duration.zero);
      when(() => save(any())).thenAnswer((_) async => right(unit));
      when(
        () => getHemisphere(any()),
      ).thenAnswer((_) async => left(const StorageFailure('unreadable')));
      bloc.add(const HemispherePreferenceSelected(HemispherePreference.south));
    },
    expect: () => [ready()],
    verify: (_) => expect(logger.errors.single.message, contains('unreadable')),
  );

  blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
    'refreshing follows the phase of the light without asking for the day '
    'again while the weather day is the same',
    build: build,
    act: (bloc) async {
      bloc.add(const WorldTimeDebugOpened());
      await Future<void>.delayed(Duration.zero);
      clock.set(DateTime(2027, 7, 11, 3));
      bloc.add(const WorldTimeDebugRefreshed());
    },
    expect: () => [ready(), ready(phase: LightPhase.night)],
    verify: (_) => verify(() => getDays(any())).called(1),
  );

  blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
    'refreshing after 06:00 asks for the new weather day',
    build: build,
    act: (bloc) async {
      bloc.add(const WorldTimeDebugOpened());
      await Future<void>.delayed(Duration.zero);
      when(() => getDays(any())).thenAnswer(
        (_) async =>
            right(DisplayedWeatherDays(today: tomorrow, previous: today)),
      );
      clock.set(DateTime(2027, 7, 11, 12));
      bloc.add(const WorldTimeDebugRefreshed());
    },
    expect: () => [ready(), ready(day: tomorrow)],
    verify: (_) => verify(() => getDays(any())).called(2),
  );

  for (final (preference, info, season) in [
    (HemispherePreference.south, south, winterSouth),
    (
      HemispherePreference.north,
      const HemisphereInfo(
        preference: HemispherePreference.north,
        effective: Hemisphere.north,
        regionCode: 'ES',
      ),
      summer,
    ),
    (
      HemispherePreference.automatic,
      const HemisphereInfo(
        preference: HemispherePreference.automatic,
        effective: Hemisphere.north,
        regionCode: 'ES',
      ),
      summer,
    ),
  ]) {
    blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
      'choosing $preference saves it and shows the hemisphere in use; the '
      'day of today stays (RF-46, RF-8)',
      build: build,
      act: (bloc) async {
        bloc.add(const WorldTimeDebugOpened());
        await Future<void>.delayed(Duration.zero);
        when(() => save(any())).thenAnswer((_) async => right(unit));
        when(() => getHemisphere(any())).thenAnswer((_) async => right(info));
        bloc.add(HemispherePreferenceSelected(preference));
      },
      expect: () => [
        ready(),
        if (info != north) ready(info: info, season: season),
      ],
      verify: (_) {
        verify(() => save(preference)).called(1);
        verify(() => getDays(any())).called(1);
      },
    );
  }

  blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
    'a preference that cannot be saved is shown as failed and logged',
    build: build,
    act: (bloc) async {
      bloc.add(const WorldTimeDebugOpened());
      await Future<void>.delayed(Duration.zero);
      when(
        () => save(any()),
      ).thenAnswer((_) async => left(const StorageFailure('full')));
      bloc.add(const HemispherePreferenceSelected(HemispherePreference.south));
    },
    expect: () => [ready(), ready(failed: true)],
    verify: (_) => expect(logger.errors.single.message, contains('full')),
  );

  blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
    'a later change that works takes the failure away',
    build: build,
    act: (bloc) async {
      bloc.add(const WorldTimeDebugOpened());
      await Future<void>.delayed(Duration.zero);
      when(
        () => save(any()),
      ).thenAnswer((_) async => left(const StorageFailure('full')));
      bloc.add(const HemispherePreferenceSelected(HemispherePreference.south));
      await Future<void>.delayed(Duration.zero);
      when(() => save(any())).thenAnswer((_) async => right(unit));
      when(() => getHemisphere(any())).thenAnswer((_) async => right(south));
      bloc.add(const HemispherePreferenceSelected(HemispherePreference.south));
    },
    expect: () => [
      ready(),
      ready(failed: true),
      ready(info: south, season: winterSouth),
    ],
  );

  blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
    'forcing a weather and a season, and taking them away, only changes '
    'the state: nothing is saved and no day is asked for (RF-47)',
    build: build,
    act: (bloc) async {
      bloc.add(const WorldTimeDebugOpened());
      await Future<void>.delayed(Duration.zero);
      bloc
        ..add(const WeatherForced(Weather.storm))
        ..add(const SeasonForced(Season.winter))
        ..add(const WeatherForced(null))
        ..add(const SeasonForced(null));
    },
    expect: () => [
      ready(),
      ready(overrides: const WorldOverrides(weather: Weather.storm)),
      ready(
        overrides: const WorldOverrides(
          weather: Weather.storm,
          season: Season.winter,
        ),
      ),
      ready(overrides: const WorldOverrides(season: Season.winter)),
      ready(),
    ],
    verify: (_) {
      verify(() => getDays(any())).called(1);
      verifyNever(() => save(any()));
    },
  );

  blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
    'what is forced before the section is read is kept',
    build: build,
    act: (bloc) => bloc
      ..add(const WeatherForced(Weather.fog))
      ..add(const WorldTimeDebugOpened()),
    expect: () => [
      ready(overrides: const WorldOverrides(weather: Weather.fog)),
    ],
  );

  blocTest<WorldTimeDebugBloc, WorldTimeDebugState>(
    'opening again keeps what is forced: it lasts while the app is open',
    build: build,
    act: (bloc) async {
      bloc.add(const WorldTimeDebugOpened());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SeasonForced(Season.autumn));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const WorldTimeDebugOpened());
    },
    expect: () => [
      ready(),
      ready(overrides: const WorldOverrides(season: Season.autumn)),
    ],
  );

  test('the events and the states compare by value', () {
    expect(
      const WeatherForced(Weather.rain),
      const WeatherForced(Weather.rain),
    );
    expect(
      const SeasonForced(Season.spring),
      isNot(const SeasonForced(Season.summer)),
    );
    expect(
      const HemispherePreferenceSelected(HemispherePreference.north),
      const HemispherePreferenceSelected(HemispherePreference.north),
    );
    expect(ready(), ready());
    expect(ready(), isNot(ready(failed: true)));
  });
}
