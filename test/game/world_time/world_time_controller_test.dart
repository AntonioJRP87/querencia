import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/light_sample.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_blend.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/effect_mix.dart';
import 'package:querencia/features/world_time/domain/services/world_conditions_model.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';
import 'package:querencia/game/world_time/measure_light.dart';
import 'package:querencia/game/world_time/world_time_controller.dart';

import '../../features/world_time/domain/usecases/world_time_test_rules.dart';
import '../../support/fake_app_logger.dart';
import '../../support/fake_game_clock.dart';
import '../../support/real_world_time_rules.dart';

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
  WorldTimeRules? rules,
}) => WorldTimeSetup(
  rules: rules ?? testWorldTimeRules,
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

  WorldTimeController controller([WorldTimeSetup? setup, Random? random]) =>
      WorldTimeController(
        setup: setup ?? _setup(),
        clock: clock,
        getDisplayedWeatherDays: getDays,
        logger: logger,
        random: random ?? Random(7),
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

    test('an error thrown while asking keeps the days shown and is logged '
        'once, not lost', () async {
      when(() => getDays(any())).thenThrow(StateError('boom'));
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
      expect(logger.errors.single.error, isA<StateError>());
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

  group('pause and return (RF-38)', () {
    late WorldTimeRules real;
    setUpAll(() async => real = await readWorldTimeRules());

    WorldConditionsModel model() => WorldConditionsModel(real);

    LightSample lightAt(DateTime now) => model()
        .at(
          now,
          Hemisphere.north,
          today: _setup().today,
          previous: _setup().previous,
        )
        .light;

    test('the light shown is the one of the conditions while playing', () {
      final world = controller(_setup(rules: real))..update(0.016);
      expect(world.light, world.conditions.light);
      expect(world.paused, isFalse);
    });

    test('in pause nothing moves on, though the clock does', () {
      final world = controller(_setup(rules: real))..update(0.016);
      final before = world.light;
      world.pause();
      clock.set(DateTime(2027, 7, 10, 23, 30));
      world.update(0.5);
      expect(world.paused, isTrue);
      expect(world.light, before);
      verifyNever(() => getDays(any()));
    });

    test('on return the light fades in 1 s of real time from the one shown '
        'to the one of the hour seen', () {
      final noon = lightAt(DateTime(2027, 7, 10, 12));
      final night = lightAt(DateTime(2027, 7, 10, 23, 30));
      expect(night, isNot(noon));

      final world = controller(_setup(rules: real))
        ..update(0.016)
        ..pause();
      clock.set(DateTime(2027, 7, 10, 23, 30));
      world
        ..resume()
        ..update(0);
      expect(world.paused, isFalse);
      expect(world.light, noon);

      world.update(0.5);
      final half = LightSample.lerp(noon, night, 0.5);
      expect(world.light.intensity, closeTo(half.intensity, 1e-9));
      expect(world.light.b, closeTo(half.b, 1e-9));

      world.update(0.5);
      expect(world.light, night);
      world.update(0.5);
      expect(world.light, night);
    });

    test('a return in the middle of the dawn shows the dawn at that '
        'point', () {
      final world = controller(_setup(rules: real))
        ..update(0.016)
        ..pause();
      final dawn = DateTime(2027, 7, 10, 6, 30);
      clock.set(dawn);
      world
        ..resume()
        ..update(1);
      expect(world.light, lightAt(dawn));
      expect(
        world.conditions.phase,
        model().dayLight.phaseAt(390, world.conditions.season),
      );
    });

    test('without a return fade in the data, the return is at once', () {
      final world = controller()
        ..update(0.016)
        ..pause();
      clock.set(DateTime(2027, 7, 10, 23, 30));
      world
        ..resume()
        ..update(0);
      expect(world.light, world.conditions.light);
    });
  });

  group('the flashes of a storm (RF-31, RNF-2)', () {
    late WorldTimeRules real;
    setUpAll(() async => real = await readWorldTimeRules());

    WorldTimeSetup storm() =>
        _setup(rules: real, today: _day(_july10, Weather.storm));

    /// The seconds at which a flash is lit, frame by frame for [seconds].
    List<double> onsets(WorldTimeController world, double seconds) {
      const dt = 0.01;
      final starts = <double>[];
      var wasLit = false;
      for (var t = 0.0; t < seconds; t += dt) {
        world.update(dt);
        if (world.flashLit && !wasLit) starts.add(t);
        wasLit = world.flashLit;
      }
      return starts;
    }

    test('come every 8 to 25 s and raise the light by 40 % while lit', () {
      final world = controller(storm(), Random(3));
      final starts = onsets(world, 200);
      expect(starts.length, greaterThanOrEqualTo(7));
      for (var i = 1; i < starts.length; i++) {
        final gap = starts[i] - starts[i - 1];
        expect(gap, greaterThanOrEqualTo(8 - 0.02));
        expect(gap, lessThanOrEqualTo(25 + 0.02));
      }
    });

    test('while lit, the light is the one of the conditions boosted', () {
      final world = controller(storm(), Random(3));
      var seenLit = false;
      for (var i = 0; i < 3000 && !seenLit; i++) {
        world.update(0.01);
        seenLit = world.flashLit;
      }
      expect(seenLit, isTrue);
      expect(
        world.light,
        world.conditions.light.boosted(real.effects.flash.boost),
      );
    });

    test('never more than 3 in a second', () {
      final world = controller(storm(), Random(11));
      final starts = onsets(world, 300);
      for (final start in starts) {
        final inASecond = starts.where((s) => s >= start && s < start + 1);
        expect(inASecond.length, lessThanOrEqualTo(3));
      }
    });

    test('the same seed gives the same flashes', () {
      final first = onsets(controller(storm(), Random(5)), 100);
      final second = onsets(controller(storm(), Random(5)), 100);
      expect(first, second);
    });

    test('there are none outside the storm', () {
      final world = controller(_setup(rules: real), Random(3));
      expect(onsets(world, 100), isEmpty);
    });

    test('there are none in pause, and a lit one is put out', () {
      final world = controller(storm(), Random(3));
      while (!world.flashLit) {
        world.update(0.01);
      }
      world.pause();
      expect(world.flashLit, isFalse);
      expect(onsets(world, 100), isEmpty);
    });

    test('a lit flash is put out when the storm is no longer seen', () {
      final world = controller(_setup(rules: real), Random(3))
        ..setOverrides(const WorldOverrides(weather: Weather.storm));
      while (!world.flashLit) {
        world.update(0.01);
      }
      world
        ..setOverrides(const WorldOverrides(weather: Weather.sunny))
        ..update(0.01);
      expect(world.flashLit, isFalse);
      expect(world.light, world.conditions.light);
    });

    test('a forced storm has flashes too', () {
      final world = controller(_setup(rules: real), Random(3))
        ..setOverrides(const WorldOverrides(weather: Weather.storm));
      expect(onsets(world, 60), isNotEmpty);
    });
  });

  group('the light of the measure (RNF-1, D-9)', () {
    late WorldTimeRules real;
    setUpAll(() async => real = await readWorldTimeRules());

    test('off leaves no light and no effects, even with a forced storm', () {
      final world = controller(_setup(rules: real))
        ..setOverrides(const WorldOverrides(weather: Weather.storm))
        ..setMeasureLight(MeasureLight.off)
        ..update(0.016);

      expect(world.measureLight, MeasureLight.off);
      expect(world.effects.isEmpty, isTrue);
      expect(world.effects.flashes, 0);
      expect(world.light.r, 255);
      expect(world.light.g, 255);
      expect(world.light.b, 255);
      expect(world.light.intensity, 1);
    });

    test('stormNight is a storm with the night of the season of now, at '
        'noon too', () {
      final world = controller(_setup(rules: real))
        ..setMeasureLight(MeasureLight.stormNight)
        ..update(0.016);

      expect(clock.now().hour, 12);
      expect(world.conditions.phase, LightPhase.night);
      expect(world.conditions.season, Season.summer);
      expect(world.conditions.blend, const WeatherBlend.still(Weather.storm));
      expect(world.effects.storm.count, real.effects.storm.count);
      expect(world.effects.flashes, 1);
      final night = WorldConditionsModel(real).at(
        DateTime(2027, 7, 10, 0, 30),
        Hemisphere.north,
        today: _day(_july10, Weather.sunny),
        previous: null,
        overrides: const WorldOverrides(weather: Weather.storm),
      );
      expect(world.conditions.light, night.light);
    });

    test('stormNight keeps a forced season', () {
      final world = controller(_setup(rules: real))
        ..setOverrides(const WorldOverrides(season: Season.winter))
        ..setMeasureLight(MeasureLight.stormNight)
        ..update(0.016);
      expect(world.conditions.season, Season.winter);
      expect(world.conditions.phase, LightPhase.night);
    });

    test('without a light of the measure the world is the one of the hour '
        'again', () {
      final world = controller(_setup(rules: real))
        ..setMeasureLight(MeasureLight.stormNight)
        ..update(0.016)
        ..setMeasureLight(null)
        ..update(0.016);
      expect(world.measureLight, isNull);
      expect(world.conditions.phase, LightPhase.day);
      expect(world.effects.isEmpty, isTrue);
    });
  });
}
