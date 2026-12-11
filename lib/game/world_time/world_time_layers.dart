import 'dart:math';

import 'package:flame/components.dart';
import 'package:querencia/game/world_time/components/fog_effect_component.dart';
import 'package:querencia/game/world_time/components/light_layer_component.dart';
import 'package:querencia/game/world_time/components/rain_effect_component.dart';
import 'package:querencia/game/world_time/components/snow_effect_component.dart';
import 'package:querencia/game/world_time/world_time_controller.dart';

/// Where the layers of the world time go in the viewport (plan 009, §2).
/// They are below 0, so the joystick, the action button and anything else
/// of the interface (0 or more) are drawn on top and are not tinted
/// (RF-12).
abstract final class WorldTimeLayerPriority {
  /// The fog, at the back.
  static const int fog = -40;

  /// The rain, the storm and the snow.
  static const int rain = -30;

  /// The light, over the effects, so at night it tints them too (RF-37).
  static const int light = -20;
}

/// The layers that show the world time worked out by [controller]: the fog,
/// the rain, the storm, the snow and the light, each with its priority. They
/// go in the viewport, so they cover the whole view, also outside the map,
/// and move with the camera (RF-36, plan D-5). [random] places the drops and
/// the flakes.
List<PositionComponent> worldTimeLayers(
  WorldTimeController controller,
  Random random,
) {
  final effects = controller.rules.effects;
  bool paused() => controller.paused;
  return [
    FogEffectComponent(fog: () => controller.effects.fog, paused: paused)
      ..priority = WorldTimeLayerPriority.fog,
    RainEffectComponent(
      drops: () => controller.effects.rain,
      capacity: effects.rain.count,
      paused: paused,
      random: random,
    )..priority = WorldTimeLayerPriority.rain,
    RainEffectComponent(
      drops: () => controller.effects.storm,
      capacity: effects.storm.count,
      paused: paused,
      random: random,
    )..priority = WorldTimeLayerPriority.rain,
    SnowEffectComponent(
      flakes: () => controller.effects.snow,
      capacity: effects.snow.count,
      paused: paused,
      random: random,
    )..priority = WorldTimeLayerPriority.rain,
    LightLayerComponent(light: () => controller.light)
      ..priority = WorldTimeLayerPriority.light,
  ];
}
