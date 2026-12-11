import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_blend.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/services/effect_mix.dart';
import 'package:querencia/features/world_time/domain/services/world_conditions_model.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';
import 'package:querencia/game/world_time/world_time_controller.dart';

import '../../features/world_time/domain/usecases/world_time_test_rules.dart';
import '../../support/fake_app_logger.dart';
import '../../support/fake_game_clock.dart';

class _MockGetDisplayedWeatherDays extends Mock
    implements GetDisplayedWeatherDays {}

WeatherDay _day(LocalDate date, Weather weather, [Season? season]) =>
    WeatherDay(date: date, season: season ?? Season.summer, morning: weather);

const _july10 = LocalDate(2027, 7, 10);
const _july11 = LocalDate(2027, 7, 11);

WorldTimeSetup _setup({
  Hemisphere hemisphere = Hemisphere.north,
  WeatherDay? today,
  WeatherDay? previous,
}) => WorldTimeSetup(
  rules: testWorldTimeRules,
  hemisphere: HemisphereInfo(
    preference: null,
    effective: hemisphere,
    regionCode: null,
  ),
  gameSave: GameSave(seed: 1, createdAt: DateTime(2027, 4, 1, 9)),
  today: today ?? _day(_july10, Weather.sunny),
  previous: previous ?? _day(const LocalDate(2027, 7, 9), Weather.sunny),
);

void main() {
  late FakeGameClock clock;
  late _MockGetDisplayedWeatherDays getDays;
  late FakeAppLogger logger;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    clock = FakeGameClock(DateTime(2027, 7, 10, 12));
    getDays = _MockGetDisplayedWeatherDays();
    logger = FakeAppLogger();
  });

  WorldTimeController controller([WorldTimeSetup? setup]) =>
      WorldTimeController(
        setup: setup ?? _setup(),
        clock: clock,
        getDisplayedWeatherDays: getDays,
        logger: logger,
      );

  void answer(WeatherDay today, [WeatherDay? previous]) =>
      when(
        () => getDays(any()),
      ).thenAnswer(
        (_) async =>
            right(DisplayedWeatherDays(today: today, previous: previous)),
      );

  group('the conditions of each frame', () {
    test('are the ones of the model at the hour of the clock', () {
      final world = controller()..update(0.016);
      final expected = WorldConditionsModel(testWorldTimeRules).at(
        DateTime(2027, 7, 10, 12),
        Hemisphere.north,
        today: _setup().today,
        previous: _setup().previous,
      );
      expect(world.conditions, expected);
      expect(
        world.effects,
        EffectMix(testWorldTimeRules.effects).at(expected.blend),
      );
    });

    test('are there before the first frame', () {
      final world = controller();
      expect(world.conditions.season, Season.summer);
      expect(world.conditions.blend, const WeatherBlend.still(Weather.sunny));
    });

    test('follow the clock, also at ×1440 (RF-39, RF-44)', () {
      final world = controller()..update(0.016);
      clock.set(DateTime(2027, 7, 10, 23, 30));
      world.update(0.016);
      final expected = WorldConditionsModel(testWorldTimeRules).at(
        DateTime(2027, 7, 10, 23, 30),
        Hemisphere.north,
        today: _setup().today,
        previous: _setup().previous,
      );
      expect(world.conditions, expected);
    });

    test('a jump of the clock is seen at once, without a fade '
        '(RF-44)', () {
      answer(_day(const LocalDate(2027, 12, 25), Weather.snow, Season.winter));
      final world = controller()..update(0.016);
      clock.set(DateTime(2027, 12, 25, 12));
      world.update(0.016);
      expect(world.conditions.season, Season.winter);
    });
  });

  group('the weather days', () {
    test('are not asked for while the weather day does not change', () {
      controller()
        ..update(0.016)
        ..update(0.016);
      verifyNever(() => getDays(any()));
    });

    test('at 06:00 the days of the new weather day are asked for and '
        'used (RF-28)', () async {
      answer(_day(_july11, Weather.fog), _day(_july10, Weather.sunny));
      final world = controller();
      clock.set(DateTime(2027, 7, 11, 5, 59));
      world.update(0.016);
      verifyNever(() => getDays(any()));

      clock.set(DateTime(2027, 7, 11, 6, 30));
      world.update(0.016);
      await world.settled();
      world.update(0.016);

      verify(() => getDays(any())).called(1);
      expect(world.conditions.weatherDate, _july11);
      expect(world.conditions.blend, const WeatherBlend.still(Weather.fog));
    });

    test('only one request at a time; the frames in between go on with '
        'the days they have', () async {
      final pending = Completer<Either<Failure, DisplayedWeatherDays>>();
      when(() => getDays(any())).thenAnswer((_) => pending.future);
      final world = controller();
      clock.set(DateTime(2027, 7, 11, 12));
      world
        ..update(0.016)
        ..update(0.016)
        ..update(0.016);
      verify(() => getDays(any())).called(1);
      expect(world.conditions.weatherDate, _july10);

      pending.complete(
        right(
          DisplayedWeatherDays(
            today: _day(_july11, Weather.rain),
            previous: null,
          ),
        ),
      );
      await world.settled();
      world.update(0.016);
      expect(world.conditions.weatherDate, _july11);
    });

    test('a clock that goes back to a resolved day shows that day '
        '(RF-40)', () async {
      final stored = _day(const LocalDate(2027, 5, 2), Weather.rain);
      answer(stored);
      final world = controller();
      clock.set(DateTime(2027, 5, 2, 12));
      world.update(0.016);
      await world.settled();
      world.update(0.016);
      expect(world.conditions.weatherDate, const LocalDate(2027, 5, 2));
      expect(world.conditions.blend, const WeatherBlend.still(Weather.rain));
    });

    test('before the creation of the game, the day of the creation is '
        'asked for only once (RF-41)', () async {
      final creation = _day(const LocalDate(2027, 4, 1), Weather.sunny);
      answer(creation);
      final world = controller();
      clock.set(DateTime(2027, 3, 1, 12));
      world.update(0.016);
      await world.settled();
      world
        ..update(0.016)
        ..update(0.016);
      await world.settled();
      verify(() => getDays(any())).called(1);
      expect(world.conditions.weatherDate, const LocalDate(2027, 4, 1));
    });

    test('a change of time zone that changes the weather day asks for the '
        'days again (RF-29)', () async {
      answer(_day(const LocalDate(2027, 7, 9), Weather.cloudy));
      final world = controller();
      // The clock now shows an hour of another zone, before 06:00.
      clock.set(DateTime(2027, 7, 10, 4));
      world.update(0.016);
      await world.settled();
      world.update(0.016);
      verify(() => getDays(any())).called(1);
      expect(world.conditions.weatherDate, const LocalDate(2027, 7, 9));
    });

    test('a failure keeps the days shown and is logged once', () async {
      when(
        () => getDays(any()),
      ).thenAnswer((_) async => left(const StorageFailure('broken')));
      final world = controller();
      clock.set(DateTime(2027, 7, 11, 12));
      world.update(0.016);
      await world.settled();
      world
        ..update(0.016)
        ..update(0.016);
      await world.settled();

      verify(() => getDays(any())).called(1);
      expect(world.conditions.weatherDate, _july10);
      expect(logger.errors, hasLength(1));
      expect(logger.errors.single.message, contains('broken'));
    });
  });

  group('the dev tools', () {
    test('a forced weather and season are seen in the next frame, and '
        'taken away (RF-47)', () {
      final world = controller()
        ..update(0.016)
        ..setOverrides(
          const WorldOverrides(weather: Weather.storm, season: Season.winter),
        );
      expect(world.overrides.weather, Weather.storm);
      world.update(0.016);
      expect(world.conditions.blend, const WeatherBlend.still(Weather.storm));
      expect(world.conditions.season, Season.winter);
      expect(world.effects.flashes, 1);

      world
        ..setOverrides(WorldOverrides.none)
        ..update(0.016);
      expect(world.conditions.blend, const WeatherBlend.still(Weather.sunny));
      expect(world.conditions.season, Season.summer);
      verifyNever(() => getDays(any()));
    });

    test('a change of hemisphere changes the season at once and keeps the '
        'weather of the day (RF-8)', () {
      final world = controller()..update(0.016);
      expect(world.hemisphere, Hemisphere.north);
      world
        ..setHemisphere(Hemisphere.south)
        ..update(0.016);
      expect(world.hemisphere, Hemisphere.south);
      expect(world.conditions.season, Season.winter);
      expect(world.conditions.blend, const WeatherBlend.still(Weather.sunny));
      verifyNever(() => getDays(any()));
    });

    test('starts in the hemisphere of the setup', () {
      final world = controller(_setup(hemisphere: Hemisphere.south));
      expect(world.conditions.season, Season.winter);
    });
  });
}
