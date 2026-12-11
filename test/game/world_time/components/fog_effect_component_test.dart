import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/game/world_time/components/fog_effect_component.dart';

import '../../../support/real_world_time_rules.dart';
import '../../../support/recording_canvas.dart';

const _fog = FogEffect(
  rgb: 0xDCE3E8,
  opacity: 0.35,
  bandOpacity: 0.1,
  bandSpeedDp: 6,
);

const _none = FogEffect(
  rgb: 0xDCE3E8,
  opacity: 0,
  bandOpacity: 0,
  bandSpeedDp: 6,
);

void main() {
  late RecordingCanvas canvas;
  setUp(() => canvas = RecordingCanvas());

  FogEffectComponent fog(
    FogEffect Function() effect, {
    bool Function()? paused,
  }) =>
      FogEffectComponent(fog: effect, paused: paused ?? () => false)
        ..onGameResize(Vector2(800, 360));

  test('draws a veil over the whole view with the colour and opacity of the '
      'data (RF-33, RF-35)', () {
    fog(() => _fog).render(canvas);
    final veil = canvas.rects.first;
    expect(veil.rect, const Rect.fromLTWH(0, 0, 800, 360));
    expect(veil.hasShader, isFalse);
    expect((veil.color.r * 255).round(), 0xDC);
    expect((veil.color.g * 255).round(), 0xE3);
    expect((veil.color.b * 255).round(), 0xE8);
    expect(veil.color.a, closeTo(0.35, 0.01));
  });

  test('draws two bands with a gradient over the veil', () {
    fog(() => _fog).render(canvas);
    expect(canvas.rects, hasLength(3));
    final bands = canvas.rects.skip(1).toList();
    expect(bands.every((band) => band.hasShader), isTrue);
    for (final band in bands) {
      expect(band.rect.width, 800);
      expect(band.rect.top, greaterThanOrEqualTo(0));
      expect(band.rect.bottom, lessThanOrEqualTo(360));
    }
    expect(bands.first.rect.top, isNot(bands.last.rect.top));
  });

  test('with level 0 (no fog) draws nothing (RF-34)', () {
    fog(() => _none).render(canvas);
    expect(canvas.rects, isEmpty);
  });

  test('with only the veil faded in, draws the veil and its share of the '
      'bands', () {
    fog(
      () => const FogEffect(
        rgb: 0xDCE3E8,
        opacity: 0.175,
        bandOpacity: 0.05,
        bandSpeedDp: 6,
      ),
    ).render(canvas);
    expect(canvas.rects.first.color.a, closeTo(0.175, 0.01));
    expect(canvas.rects, hasLength(3));
  });

  test('the bands move at the speed of the data and come round the '
      'view', () {
    final layer = fog(() => _fog);
    final start = layer.bandOffset;
    layer.update(1);
    expect(layer.bandOffset - start, closeTo(6, 0.06));
    layer.update(800 / 6);
    expect(layer.bandOffset, inInclusiveRange(0, 800));
    expect(layer.bandOffset, closeTo(start + 6, 0.06));
  });

  test('the bands do not move in pause', () {
    var paused = true;
    final layer = fog(() => _fog, paused: () => paused);
    final start = layer.bandOffset;
    layer.update(10);
    expect(layer.bandOffset, start);
    paused = false;
    layer.update(1);
    expect(layer.bandOffset, closeTo(start + 6, 0.06));
  });

  test('takes the veil of the real data', () async {
    final rules = await readWorldTimeRules();
    fog(() => rules.effects.fog).render(canvas);
    expect(
      canvas.rects.first.color.a,
      closeTo(rules.effects.fog.opacity, 0.01),
    );
  });
}
