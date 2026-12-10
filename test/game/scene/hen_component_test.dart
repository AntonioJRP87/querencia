import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_action.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_wander_rules.dart';
import 'package:querencia/features/world_scene/domain/services/hen_brain.dart';
import 'package:querencia/features/world_scene/domain/services/hen_surroundings.dart';
import 'package:querencia/game/scene/hen_component.dart';

import '../../support/controls_files_check.dart';
import '../../support/fake_animal_art.dart';

const _mapRules = MapRules(
  tileWidth: 128,
  tileHeight: 64,
  renderScale: 2,
  testObjectBaseTiles: 1,
  cameraMarginTiles: 1,
  cameraMarginVerticalTiles: 1.5,
);

// The values of assets/data/world_scenes.json.
const _wander = HenWanderRules(
  restMinSeconds: 2,
  restMaxSeconds: 6,
  walkMaxTiles: 3,
  eatMinSeconds: 1,
  eatMaxSeconds: 3,
  restWeight: 50,
  walkWeight: 30,
  eatWeight: 20,
  recomputeSeconds: 2,
  separationTiles: 0.5,
);

class _Surroundings implements HenSurroundings {
  _Surroundings({this.open = true});

  bool open;

  @override
  bool isFreeSpot(MapPoint point) => open;

  @override
  bool isSegmentFree(MapPoint from, MapPoint to) => open;
}

void main() {
  final projection = IsometricProjection.forMap(
    rules: _mapRules,
    heightInTiles: 100,
  );
  const start = MapPoint(x: 50, y: 50);
  const henSpeed = 0.29;

  Future<(HenComponent, FlameGame)> mount(
    WidgetTester tester, {
    _Surroundings? surroundings,
    int seed = 1,
  }) async {
    final bundle = await loadFakeArt(tester);
    final controls = await tester.runAsync(readControlsRules);
    final hen = HenComponent(
      art: bundle,
      controls: controls!,
      projection: projection,
      base: start,
      order: 5,
      tag: 'hen-0',
      brain: HenBrain(_wander, math.Random(seed)),
      surroundings: surroundings ?? _Surroundings(),
    );
    final game = FlameGame();
    await tester.pumpWidget(GameWidget(game: game));
    await tester.runAsync(() async {
      await game.toBeLoaded();
      await game.world.add(hen);
    });
    game.update(0);
    return (hen, game);
  }

  double distance(MapPoint a, MapPoint b) =>
      math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));

  testWidgets('is a hen: its art is the hen and it starts at rest', (
    tester,
  ) async {
    final (hen, _) = await mount(tester);

    expect(hen.id, 'hen');
    expect(hen.tag, 'hen-0');
    expect(hen.animation, 'idle');
    expect(hen.brain.activity, HenActivity.rest);
  });

  testWidgets('never goes faster than its walk, whatever the frames', (
    tester,
  ) async {
    final (hen, game) = await mount(tester);

    for (final dt in [0.016, 0.033, 0.1, 0.5]) {
      var before = hen.base;
      for (var i = 0; i < 400; i++) {
        game.update(dt);
        expect(
          distance(before, hen.base),
          lessThanOrEqualTo(henSpeed * dt + 1e-9),
          reason: 'dt $dt, frame $i',
        );
        before = hen.base;
      }
    }
  });

  testWidgets('rests, walks and eats, and shows each of them', (tester) async {
    final (hen, game) = await mount(tester);
    final activities = <HenActivity>{};
    final animations = <String>{};

    for (var i = 0; i < 6000; i++) {
      game.update(0.05);
      activities.add(hen.brain.activity);
      animations.add(hen.animation);
    }

    expect(activities, HenActivity.values.toSet());
    expect(animations, containsAll(['idle', 'walk', 'eat']));
  });

  testWidgets('it only moves while it walks, in a straight line to a point at '
      '3 tiles at most', (tester) async {
    final (hen, game) = await mount(tester);
    MapPoint? from;
    MapPoint? to;
    var checked = 0;

    for (var i = 0; i < 6000; i++) {
      final before = hen.base;
      game.update(0.05);
      final moved = distance(before, hen.base);
      if (hen.brain.activity != HenActivity.walk) {
        expect(moved, lessThan(1e-9), reason: 'moved at rest, frame $i');
        from = null;
        to = null;
        continue;
      }
      final target = hen.brain.target!;
      if (target != to) {
        // A new walk: it sets out from where it was a frame ago.
        from = before;
        to = target;
      }
      final length = distance(from!, to!);
      expect(length, lessThanOrEqualTo(3 + 0.05 + 1e-9));
      if (length > 1e-9) {
        // It is on the line from where it set out to the target.
        final offLine = _crossProduct(from, to, hen.base).abs() / length;
        expect(offLine, lessThan(1e-6), reason: 'frame $i');
        checked++;
      }
    }

    expect(checked, greaterThan(0));
  });

  testWidgets('it does not set out when there is nowhere free', (tester) async {
    final (hen, game) = await mount(
      tester,
      surroundings: _Surroundings(open: false),
    );

    for (var i = 0; i < 4000; i++) {
      game.update(0.05);
    }

    expect(hen.base, start);
    expect(hen.brain.activity, isNot(HenActivity.walk));
  });

  testWidgets('it stops where it is if its way is blocked', (tester) async {
    final surroundings = _Surroundings();
    final (hen, game) = await mount(tester, surroundings: surroundings);
    while (hen.brain.activity != HenActivity.walk) {
      game.update(0.05);
    }

    surroundings.open = false;
    // The brain checks its way at least every 2 seconds.
    for (var i = 0; i < 80; i++) {
      game.update(0.05);
    }

    expect(hen.brain.activity, isNot(HenActivity.walk));
  });

  testWidgets('a paused hen thinks and moves no more', (tester) async {
    final (hen, game) = await mount(tester);
    for (var i = 0; i < 400; i++) {
      game.update(0.05);
    }
    final before = hen.base;
    final activity = hen.brain.activity;

    hen.paused = true;
    for (var i = 0; i < 400; i++) {
      game.update(0.05);
    }

    expect(hen.base, before);
    expect(hen.brain.activity, activity);
  });

  testWidgets('when it comes back it starts again by resting', (tester) async {
    final (hen, game) = await mount(tester);
    while (hen.brain.activity != HenActivity.walk) {
      game.update(0.05);
    }

    hen
      ..paused = true
      ..resume();

    expect(hen.paused, isFalse);
    expect(hen.brain.activity, HenActivity.rest);
  });

  testWidgets('a hen out of the view goes on thinking and walking', (
    tester,
  ) async {
    final (hen, game) = await mount(tester);
    hen.position.setValues(9000, 0);
    hen.cull(const Rect.fromLTWH(0, 0, 100, 100), marginPx: 128);
    final seen = <HenActivity>{};

    for (var i = 0; i < 6000; i++) {
      game.update(0.05);
      seen.add(hen.brain.activity);
    }

    expect(hen.culled, isTrue);
    expect(seen, contains(HenActivity.walk));
  });
}

double _crossProduct(MapPoint a, MapPoint b, MapPoint p) =>
    (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x);
