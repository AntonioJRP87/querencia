import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';
import 'package:querencia/game/world_time/components/fog_effect_component.dart';
import 'package:querencia/game/world_time/components/light_layer_component.dart';
import 'package:querencia/game/world_time/components/rain_effect_component.dart';
import 'package:querencia/game/world_time/components/snow_effect_component.dart';
import 'package:querencia/game/world_time/world_time_controller.dart';
import 'package:querencia/game/world_time/world_time_layers.dart';

import '../../support/fake_app_logger.dart';
import '../../support/fake_game_clock.dart';
import '../../support/real_world_time_rules.dart';
import '../../support/recording_canvas.dart';

class _MockGetDisplayedWeatherDays extends Mock
    implements GetDisplayedWeatherDays {}

void main() {
  late WorldTimeRules rules;
  setUpAll(() async => rules = await readWorldTimeRules());

  WorldTimeController controller() => WorldTimeController(
    setup: WorldTimeSetup(
      rules: rules,
      hemisphere: const HemisphereInfo(
        preference: null,
        effective: Hemisphere.north,
        regionCode: null,
      ),
      gameSave: GameSave(seed: 1, createdAt: DateTime(2027, 4, 2)),
      today: WeatherDay(
        date: const LocalDate(2027, 7, 10),
        season: Season.summer,
        morning: Weather.sunny,
      ),
      previous: null,
    ),
    clock: FakeGameClock(DateTime(2027, 7, 10, 23)),
    getDisplayedWeatherDays: _MockGetDisplayedWeatherDays(),
    logger: FakeAppLogger(),
    random: Random(1),
  );

  test('the fog goes at the back, then the rain, the storm and the snow, '
      'and the light on top; all under the interface (RF-12, RF-36)', () {
    final layers = worldTimeLayers(controller(), Random(1));
    expect(layers, hasLength(5));
    final fog = layers.whereType<FogEffectComponent>().single;
    final rain = layers.whereType<RainEffectComponent>().toList();
    final snow = layers.whereType<SnowEffectComponent>().single;
    final light = layers.whereType<LightLayerComponent>().single;
    expect(rain, hasLength(2));
    expect(fog.priority, WorldTimeLayerPriority.fog);
    expect(rain.every((r) => r.priority == WorldTimeLayerPriority.rain), true);
    expect(snow.priority, WorldTimeLayerPriority.rain);
    expect(light.priority, WorldTimeLayerPriority.light);
    expect(WorldTimeLayerPriority.fog, lessThan(WorldTimeLayerPriority.rain));
    expect(
      WorldTimeLayerPriority.rain,
      lessThan(WorldTimeLayerPriority.light),
    );
    expect(WorldTimeLayerPriority.light, lessThan(0));
  });

  test('each layer draws what the controller says', () {
    final world = controller()
      ..setOverrides(const WorldOverrides(weather: Weather.storm));
    final layers = worldTimeLayers(world, Random(1));
    for (final layer in layers) {
      layer.onGameResize(Vector2(800, 360));
    }
    world.update(0.016);

    final canvas = RecordingCanvas();
    for (final layer in layers) {
      layer.render(canvas);
    }
    // Storm at night: the drops of the storm and the light of the night.
    expect(canvas.points, hasLength(1));
    expect(
      canvas.points.single.points.length,
      rules.effects.storm.count * 4,
    );
    expect(canvas.rects, hasLength(1));
  });
}
