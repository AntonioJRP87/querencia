import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/light_sample.dart';
import 'package:querencia/game/world_time/components/light_layer_component.dart';

import '../../../support/real_world_time_rules.dart';
import '../../../support/recording_canvas.dart';

const _white = LightSample(r: 255, g: 255, b: 255, intensity: 1);
const _night = LightSample(r: 227, g: 239, b: 255, intensity: 0.54);

int _channel(double value) => (value * 255).round();

void main() {
  late RecordingCanvas canvas;
  setUp(() => canvas = RecordingCanvas());

  test('covers the whole view, also after it changes size', () {
    final layer = LightLayerComponent(light: () => _night)
      ..onGameResize(Vector2(800, 360))
      ..render(canvas);
    expect(canvas.rects.single.rect, const Rect.fromLTWH(0, 0, 800, 360));

    canvas.clear();
    layer
      ..onGameResize(Vector2(1000, 450))
      ..render(canvas);
    expect(canvas.rects.single.rect, const Rect.fromLTWH(0, 0, 1000, 450));
  });

  test('multiplies the world by colour × intensity (RF-12, RF-15, '
      'RF-37)', () {
    LightLayerComponent(
        light: () => const LightSample(r: 200, g: 100, b: 50, intensity: 0.5),
      )
      ..onGameResize(Vector2(800, 360))
      ..render(canvas);
    final drawn = canvas.rects.single;
    expect(drawn.blendMode, BlendMode.multiply);
    expect(_channel(drawn.color.r), 100);
    expect(_channel(drawn.color.g), 50);
    expect(_channel(drawn.color.b), 25);
    expect(drawn.color.a, 1);
  });

  test('reads the light at every frame, flash included (RF-31)', () {
    var light = const LightSample(r: 255, g: 255, b: 255, intensity: 0.5);
    final layer = LightLayerComponent(light: () => light)
      ..onGameResize(Vector2(800, 360))
      ..render(canvas);
    light = light.boosted(0.4);
    layer.render(canvas);
    expect(_channel(canvas.rects.first.color.r), 128);
    expect(_channel(canvas.rects.last.color.r), 179);
  });

  test('a full white light draws nothing', () {
    LightLayerComponent(light: () => _white)
      ..onGameResize(Vector2(800, 360))
      ..render(canvas);
    expect(canvas.rects, isEmpty);
  });

  test('applies the night of the real data within 1 % (RF-35)', () async {
    final rules = await readWorldTimeRules();
    final night = rules.light.bySeason.values.first.night;
    final sample = LightSample.of(night);
    LightLayerComponent(light: () => sample)
      ..onGameResize(Vector2(800, 360))
      ..render(canvas);
    final drawn = canvas.rects.single;
    expect(
      drawn.color.r * 255,
      closeTo(sample.r * sample.intensity, 255 * 0.01),
    );
    expect(
      drawn.color.b * 255,
      closeTo(sample.b * sample.intensity, 255 * 0.01),
    );
  });
}
