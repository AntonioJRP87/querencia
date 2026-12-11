import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/game/world_time/components/snow_effect_component.dart';

import '../../../support/real_world_time_rules.dart';
import '../../../support/recording_canvas.dart';

const _snow = SnowEffect(
  count: 90,
  speedDp: 60,
  swayDp: 20,
  opacity: 0.85,
  rgb: 0xF4F6F8,
);

void main() {
  late RecordingCanvas canvas;
  setUp(() => canvas = RecordingCanvas());

  SnowEffectComponent snow(
    SnowEffect Function() effect, {
    int capacity = 90,
    int seed = 1,
    bool Function()? paused,
  }) => SnowEffectComponent(
    flakes: effect,
    capacity: capacity,
    paused: paused ?? () => false,
    random: Random(seed),
  )..onGameResize(Vector2(800, 360));

  List<Offset> flakes(DrawnPoints drawn) => [
    for (var i = 0; i < drawn.points.length; i += 2)
      Offset(drawn.points[i], drawn.points[i + 1]),
  ];

  test('draws every flake of the level in a single call, as points '
      '(RF-32, RF-35)', () {
    snow(() => _snow).render(canvas);
    expect(canvas.points, hasLength(1));
    expect(canvas.points.single.mode, PointMode.points);
    expect(flakes(canvas.points.single), hasLength(90));
  });

  test('with the colour and the opacity of the data within 1 %', () {
    snow(() => _snow).render(canvas);
    final color = canvas.points.single.color;
    expect((color.r * 255).round(), 0xF4);
    expect((color.g * 255).round(), 0xF6);
    expect((color.b * 255).round(), 0xF8);
    expect(color.a, closeTo(0.85, 0.85 * 0.01));
  });

  test('the flakes fall at the speed of the data, within 1 %', () {
    final layer = snow(() => _snow)..render(canvas);
    final before = flakes(canvas.points.single);
    canvas.clear();
    layer
      ..update(0.5)
      ..render(canvas);
    final after = flakes(canvas.points.single);
    var checked = 0;
    for (var i = 0; i < before.length; i++) {
      final dy = after[i].dy - before[i].dy;
      if (dy < 0) continue;
      expect(dy / 0.5, closeTo(60, 0.6));
      checked++;
    }
    expect(checked, greaterThan(80));
  });

  test('the flakes sway sideways no more than the data says', () {
    final layer = snow(() => _snow)..render(canvas);
    final start = flakes(canvas.points.single);
    var moved = false;
    for (var step = 0; step < 100; step++) {
      canvas.clear();
      layer
        ..update(0.05)
        ..render(canvas);
      final now = flakes(canvas.points.single);
      for (var i = 0; i < now.length; i++) {
        // A flake that left at the bottom came back at the top, elsewhere.
        if (now[i].dy < start[i].dy) continue;
        final dx = now[i].dx - start[i].dx;
        expect(dx.abs(), lessThanOrEqualTo(2 * 20 + 0.001));
        if (dx.abs() > 1) moved = true;
      }
    }
    expect(moved, isTrue);
  });

  test('with level 0 nothing is drawn (RF-34)', () {
    snow(
      () => const SnowEffect(
        count: 0,
        speedDp: 60,
        swayDp: 20,
        opacity: 0,
        rgb: 0xF4F6F8,
      ),
    ).render(canvas);
    expect(canvas.points, isEmpty);
  });

  test('the flakes stay over the view however long it snows (RF-36)', () {
    final layer = snow(() => _snow);
    for (var i = 0; i < 1200; i++) {
      layer.update(1 / 20);
    }
    layer.render(canvas);
    for (final flake in flakes(canvas.points.single)) {
      expect(flake.dx, inInclusiveRange(-50, 850));
      expect(flake.dy, inInclusiveRange(-50, 410));
    }
  });

  test('when the view changes size, the flakes keep their place in it '
      '(RF-36)', () {
    final layer = snow(
      () => const SnowEffect(
        count: 90,
        speedDp: 60,
        swayDp: 0,
        opacity: 0.85,
        rgb: 0xF4F6F8,
      ),
    )..render(canvas);
    final before = flakes(canvas.points.single);
    canvas.clear();
    layer
      ..onGameResize(Vector2(1600, 720))
      ..render(canvas);
    final after = flakes(canvas.points.single);
    for (var i = 0; i < before.length; i++) {
      expect(after[i].dx, closeTo(before[i].dx * 2, 0.01));
      expect(after[i].dy, closeTo(before[i].dy * 2, 0.01));
    }
  });

  test('the same seed gives the same flakes (RNF-5)', () {
    snow(() => _snow, seed: 4).render(canvas);
    final other = RecordingCanvas();
    snow(() => _snow, seed: 4).render(other);
    expect(other.points.single.points, canvas.points.single.points);
  });

  test('the flakes do not move in pause (RF-38)', () {
    final layer = snow(() => _snow, paused: () => true)..render(canvas);
    final before = canvas.points.single.points;
    canvas.clear();
    layer
      ..update(1)
      ..render(canvas);
    expect(canvas.points.single.points, before);
  });

  test('takes the snow of the real data', () async {
    final rules = await readWorldTimeRules();
    snow(
      () => rules.effects.snow,
      capacity: rules.effects.snow.count,
    ).render(canvas);
    expect(flakes(canvas.points.single), hasLength(rules.effects.snow.count));
  });
}
