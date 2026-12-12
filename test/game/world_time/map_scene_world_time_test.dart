import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/light_phase.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';
import 'package:querencia/game/controls/components/action_button_component.dart';
import 'package:querencia/game/controls/components/floating_joystick_component.dart';
import 'package:querencia/game/map/map_game.dart';
import 'package:querencia/game/map/map_scene_game.dart';
import 'package:querencia/game/world_time/components/light_layer_component.dart';
import 'package:querencia/game/world_time/measure_light.dart';
import 'package:querencia/game/world_time/world_time_controller.dart';
import 'package:querencia/game/world_time/world_time_inputs.dart';
import 'package:querencia/game/world_time/world_time_layers.dart';

import '../../support/controls_game_harness.dart';
import '../../support/fake_app_logger.dart';
import '../../support/fake_game_clock.dart';
import '../../support/map_world_fixture.dart';
import '../../support/real_world_time_rules.dart';
import '../../support/recording_canvas.dart';

class _MockGetDisplayedWeatherDays extends Mock
    implements GetDisplayedWeatherDays {}

void main() {
  late MapWorldFixture fixture;
  late WorldTimeRules rules;
  late FakeGameClock clock;

  setUpAll(() async {
    fixture = await MapWorldFixture.load();
    rules = await readWorldTimeRules();
  });

  setUp(() => clock = FakeGameClock(DateTime(2027, 7, 10, 23)));

  WorldTimeInputs inputs({WorldTimeRules? with_, Weather? weather}) =>
      WorldTimeInputs(
        setup: WorldTimeSetup(
          rules: with_ ?? rules,
          hemisphere: const HemisphereInfo(
            preference: null,
            effective: Hemisphere.north,
            regionCode: null,
          ),
          gameSave: GameSave(seed: 1, createdAt: DateTime(2027, 4, 2)),
          today: WeatherDay(
            date: const LocalDate(2027, 7, 10),
            season: Season.summer,
            morning: weather ?? Weather.sunny,
          ),
          previous: null,
        ),
        clock: clock,
        getDisplayedWeatherDays: _MockGetDisplayedWeatherDays(),
        logger: FakeAppLogger(),
        random: Random(1),
      );

  Future<MapGame> pumpMap(WidgetTester tester, {WorldTimeInputs? time}) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final game = MapGame(
      map: fixture.world,
      bundle: fixture.bundle,
      worldTime: time,
    );
    await tester.runAsync(() async {
      await tester.pumpWidget(GameWidget(game: game));
      await game.toBeLoaded();
    });
    await tester.pump();
    return game;
  }

  List<Component> layersOf(MapSceneGame game) =>
      game.camera.viewport.children.where((c) => c.priority < 0).toList();

  group('without world time', () {
    testWidgets('the map has no controller and no layers', (tester) async {
      final game = await pumpMap(tester);
      expect(game.worldTime, isNull);
      expect(layersOf(game), isEmpty);
      // Nothing happens with the dev tools or the background.
      game
        ..setWorldOverrides(const WorldOverrides(weather: Weather.rain))
        ..setHemisphere(Hemisphere.south)
        ..lifecycleStateChange(AppLifecycleState.paused);
    });
  });

  group('with world time', () {
    testWidgets('the map of 12 × 12 gets the controller and the five layers '
        'in the viewport (RF-12, RF-36)', (tester) async {
      final game = await pumpMap(tester, time: inputs());
      expect(game.worldTime, isA<WorldTimeController>());
      expect(game.children.whereType<WorldTimeController>(), hasLength(1));
      final layers = layersOf(game);
      expect(layers, hasLength(5));
      expect(
        layers.map((l) => l.priority).toSet(),
        {
          WorldTimeLayerPriority.fog,
          WorldTimeLayerPriority.rain,
          WorldTimeLayerPriority.light,
        },
      );
    });

    testWidgets('the layers cover the view and go with the camera '
        '(RF-36)', (tester) async {
      final game = await pumpMap(tester, time: inputs());
      final light = layersOf(game).whereType<LightLayerComponent>().single;
      expect(light.parent, game.camera.viewport);
      expect(light.position, Vector2.zero());
      expect(light.size, Vector2(800, 360));

      game.camera.viewfinder.position += Vector2(500, 300);
      game.update(0.016);
      expect(light.position, Vector2.zero());
      expect(light.size, Vector2(800, 360));
    });

    testWidgets('the controller follows the clock of the game', (tester) async {
      final game = await pumpMap(tester, time: inputs());
      game.update(0.016);
      final night = game.worldTime!.light;
      clock.set(DateTime(2027, 7, 10, 13));
      game.update(0.016);
      expect(game.worldTime!.light, isNot(night));
    });

    testWidgets('with the default setup there is nothing to draw', (
      tester,
    ) async {
      final game = await pumpMap(
        tester,
        time: inputs(with_: WorldTimeDefaults.rules),
      );
      game.update(0.016);
      expect(game.worldTime!.effects.isEmpty, isTrue);
      final canvas = RecordingCanvas();
      for (final layer in layersOf(game)) {
        layer.render(canvas);
      }
      expect(canvas.rects, isEmpty);
      expect(canvas.points, isEmpty);
    });

    testWidgets('the background pauses the world and the return fades '
        '(RF-38)', (tester) async {
      final game = await pumpMap(tester, time: inputs());
      game.lifecycleStateChange(AppLifecycleState.paused);
      expect(game.worldTime!.paused, isTrue);
      game.lifecycleStateChange(AppLifecycleState.inactive);
      expect(game.worldTime!.paused, isTrue);

      final before = game.worldTime!.light;
      clock.set(DateTime(2027, 7, 10, 13));
      game
        ..lifecycleStateChange(AppLifecycleState.resumed)
        ..update(0);
      expect(game.worldTime!.paused, isFalse);
      expect(game.worldTime!.light, before);
      game.update(1);
      expect(game.worldTime!.light, game.worldTime!.conditions.light);
    });

    testWidgets('the dev tools reach the controller (RF-8, RF-47)', (
      tester,
    ) async {
      final game = await pumpMap(tester, time: inputs());
      game
        ..setWorldOverrides(const WorldOverrides(weather: Weather.rain))
        ..setHemisphere(Hemisphere.south)
        ..update(0.016);
      expect(game.worldTime!.overrides.weather, Weather.rain);
      expect(game.worldTime!.hemisphere, Hemisphere.south);
      expect(game.worldTime!.effects.rain.count, rules.effects.rain.count);
    });

    testWidgets('the light of the measure: off draws nothing, stormNight '
        'draws the drops of a storm and the light of the night (RNF-1)', (
      tester,
    ) async {
      final game = await pumpMap(tester, time: inputs(weather: Weather.rain))
        ..setMeasureLight(MeasureLight.off)
        ..update(0.016);
      var canvas = RecordingCanvas();
      for (final layer in layersOf(game)) {
        layer.render(canvas);
      }
      expect(canvas.rects, isEmpty);
      expect(canvas.points, isEmpty);

      game
        ..setMeasureLight(MeasureLight.stormNight)
        ..update(0.016);
      canvas = RecordingCanvas();
      for (final layer in layersOf(game)) {
        layer.render(canvas);
      }
      expect(game.worldTime!.conditions.phase, LightPhase.night);
      expect(canvas.points, hasLength(1));
      expect(
        canvas.points.single.points.length,
        rules.effects.storm.count * 4,
      );
      expect(canvas.rects, isNotEmpty);
    });

    testWidgets('the light of the measure asked before the map is loaded is '
        'applied when it loads', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final game = MapGame(
        map: fixture.world,
        bundle: fixture.bundle,
        worldTime: inputs(),
      )..setMeasureLight(MeasureLight.stormNight);
      await tester.runAsync(() async {
        await tester.pumpWidget(GameWidget(game: game));
        await game.toBeLoaded();
      });
      await tester.pump();
      expect(game.worldTime!.measureLight, MeasureLight.stormNight);
    });

    testWidgets('what the dev tools ask before the map is loaded is applied '
        'when it loads (RF-8, RF-47)', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final game =
          MapGame(
              map: fixture.world,
              bundle: fixture.bundle,
              worldTime: inputs(),
            )
            ..setWorldOverrides(const WorldOverrides(season: Season.winter))
            ..setHemisphere(Hemisphere.south);
      await tester.runAsync(() async {
        await tester.pumpWidget(GameWidget(game: game));
        await game.toBeLoaded();
      });
      await tester.pump();

      expect(game.worldTime!.overrides.season, Season.winter);
      expect(game.worldTime!.hemisphere, Hemisphere.south);
    });
  });

  group('the game of the controls', () {
    late ControlsGameHarness harness;
    setUpAll(() async => harness = await ControlsGameHarness.load());

    testWidgets('the layers are under the joystick and the action button '
        '(RF-12)', (tester) async {
      final game = await harness.pump(tester, worldTime: inputs());
      final viewport = game.camera.viewport.children;
      final joystick = viewport.whereType<FloatingJoystickComponent>().single;
      final button = viewport.whereType<ActionButtonComponent>().single;
      final layers = layersOf(game);
      expect(layers, hasLength(5));
      for (final layer in layers) {
        expect(layer.priority, lessThan(joystick.priority));
        expect(layer.priority, lessThan(button.priority));
      }
    });

    testWidgets('the background pauses the world as well as the player', (
      tester,
    ) async {
      final game = await harness.pump(tester, worldTime: inputs());
      game.lifecycleStateChange(AppLifecycleState.paused);
      expect(game.worldTime!.paused, isTrue);
      game.lifecycleStateChange(AppLifecycleState.resumed);
      expect(game.worldTime!.paused, isFalse);
    });

    testWidgets('a storm draws its drops over the big map', (tester) async {
      final game = await harness.pump(
        tester,
        worldTime: inputs(weather: Weather.storm),
      );
      await harness.advance(tester, game, 100);
      final canvas = RecordingCanvas();
      for (final layer in layersOf(game)) {
        layer.render(canvas);
      }
      expect(canvas.points, hasLength(1));
      expect(
        canvas.points.single.points.length,
        rules.effects.storm.count * 4,
      );
    });
  });
}
