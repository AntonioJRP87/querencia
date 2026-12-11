import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/game/world_time/components/rain_effect_component.dart';

import '../../../support/real_world_time_rules.dart';
import '../../../support/recording_canvas.dart';

const _rain = RainEffect(
  count: 120,
  speedDp: 900,
  angleDegrees: 12,
  opacity: 0.45,
  rgb: 0xBFD0DC,
);

RainEffect _level(RainEffect effect, double share) => RainEffect(
  count: (effect.count * share).round(),
  speedDp: effect.speedDp,
  angleDegrees: effect.angleDegrees,
  opacity: effect.opacity * share,
  rgb: effect.rgb,
);

void main() {
  late RecordingCanvas canvas;
  setUp(() => canvas = RecordingCanvas());

  RainEffectComponent rain(
    RainEffect Function() effect, {
    int capacity = 120,
    int seed = 1,
    bool Function()? paused,
  }) => RainEffectComponent(
    drops: effect,
    capacity: capacity,
    paused: paused ?? () => false,
    random: Random(seed),
  )..onGameResize(Vector2(800, 360));

  /// The drops drawn, as (x0, y0, x1, y1): the head and then the tail.
  List<List<double>> lines(DrawnPoints drawn) => [
    for (var i = 0; i < drawn.points.length; i += 4)
      drawn.points.sublist(i, i + 4),
  ];

  test('draws every drop of the level in a single call, as lines '
      '(RF-30, RF-35)', () {
    rain(() => _rain).render(canvas);
    expect(canvas.points, hasLength(1));
    final drawn = canvas.points.single;
    expect(drawn.mode, PointMode.lines);
    expect(lines(drawn), hasLength(120));
  });

  test('with the colour and the opacity of the data within 1 %', () {
    rain(() => _rain).render(canvas);
    final color = canvas.points.single.color;
    expect((color.r * 255).round(), 0xBF);
    expect((color.g * 255).round(), 0xD0);
    expect((color.b * 255).round(), 0xDC);
    expect(color.a, closeTo(0.45, 0.45 * 0.01));
  });

  test('the drops are slanted by the angle of the data, within 1 %', () {
    rain(() => _rain).render(canvas);
    for (final [x0, y0, x1, y1] in lines(canvas.points.single)) {
      final angle = atan2(x0 - x1, y0 - y1) * 180 / pi;
      expect(angle, closeTo(12, 12 * 0.01));
    }
  });

  test('the drops fall at the speed of the data, within 1 %', () {
    final layer = rain(() => _rain)..render(canvas);
    final before = lines(canvas.points.single);
    canvas.clear();
    layer
      ..update(0.01)
      ..render(canvas);
    final after = lines(canvas.points.single);
    var checked = 0;
    for (var i = 0; i < before.length; i++) {
      final dy = after[i][1] - before[i][1];
      final dx = after[i][0] - before[i][0];
      // A drop that went out at the bottom came back at the top.
      if (dy < 0) continue;
      final speed = sqrt(dx * dx + dy * dy) / 0.01;
      expect(speed, closeTo(900, 9));
      checked++;
    }
    expect(checked, greaterThan(100));
  });

  test('half the level draws half the drops, half as opaque', () {
    rain(() => _level(_rain, 0.5)).render(canvas);
    expect(lines(canvas.points.single), hasLength(60));
    expect(canvas.points.single.color.a, closeTo(0.225, 0.003));
  });

  test('with level 0 nothing is drawn (RF-34)', () {
    rain(() => _level(_rain, 0)).render(canvas);
    expect(canvas.points, isEmpty);
  });

  test('never draws more drops than it has', () {
    rain(() => _rain, capacity: 50).render(canvas);
    expect(lines(canvas.points.single), hasLength(50));
  });

  test('the drops stay over the view however long it rains (RF-36)', () {
    final layer = rain(() => _rain);
    for (var i = 0; i < 600; i++) {
      layer.update(1 / 60);
    }
    layer.render(canvas);
    for (final [x0, y0, x1, y1] in lines(canvas.points.single)) {
      for (final x in [x0, x1]) {
        expect(x, inInclusiveRange(-100, 900));
      }
      for (final y in [y0, y1]) {
        expect(y, inInclusiveRange(-100, 460));
      }
    }
  });

  test('the drops are spread over the whole view', () {
    rain(() => _rain).render(canvas);
    final heads = lines(canvas.points.single);
    expect(heads.where((l) => l[0] < 400), isNotEmpty);
    expect(heads.where((l) => l[0] >= 400), isNotEmpty);
    expect(heads.where((l) => l[1] < 180), isNotEmpty);
    expect(heads.where((l) => l[1] >= 180), isNotEmpty);
  });

  test('when the view changes size, the drops keep their place in it '
      '(RF-36)', () {
    final layer = rain(() => _rain)..render(canvas);
    final before = lines(canvas.points.single);
    canvas.clear();
    layer
      ..onGameResize(Vector2(1600, 720))
      ..render(canvas);
    final after = lines(canvas.points.single);
    for (var i = 0; i < before.length; i++) {
      expect(after[i][0], closeTo(before[i][0] * 2, 0.01));
      expect(after[i][1], closeTo(before[i][1] * 2, 0.01));
    }
  });

  test('the same seed gives the same drops (RNF-5)', () {
    rain(() => _rain, seed: 9).render(canvas);
    final first = canvas.points.single.points;
    final other = RecordingCanvas();
    rain(() => _rain, seed: 9).render(other);
    expect(other.points.single.points, first);
  });

  test('the drops do not move in pause (RF-38)', () {
    final layer = rain(() => _rain, paused: () => true)..render(canvas);
    final before = canvas.points.single.points;
    canvas.clear();
    layer
      ..update(1)
      ..render(canvas);
    expect(canvas.points.single.points, before);
  });

  test('a storm of the real data has more and faster drops than the '
      'rain (RF-31)', () async {
    final rules = await readWorldTimeRules();
    expect(rules.effects.storm.count, greaterThan(rules.effects.rain.count));
    expect(
      rules.effects.storm.speedDp,
      greaterThan(rules.effects.rain.speedDp),
    );
    rain(
      () => rules.effects.storm,
      capacity: rules.effects.storm.count,
    ).render(canvas);
    expect(lines(canvas.points.single), hasLength(rules.effects.storm.count));
  });
}
