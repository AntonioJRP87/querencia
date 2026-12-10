import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/game/art/animal_actor.dart';
import 'package:querencia/game/map/depth_priority.dart';

import '../../support/controls_files_check.dart';
import '../../support/fake_animal_art.dart';
import '../../support/png_atlas.dart';

const _mapRules = MapRules(
  tileWidth: 128,
  tileHeight: 64,
  renderScale: 2,
  testObjectBaseTiles: 1,
  cameraMarginTiles: 1,
  cameraMarginVerticalTiles: 1.5,
);

late ControlsRules _rules;

double get _walk => _rules.walkTilesPerSecond;
double get _run => _rules.dogTilesPerSecond;

void main() {
  setUpAll(() async => _rules = await readControlsRules());

  final projection = IsometricProjection.forMap(
    rules: _mapRules,
    heightInTiles: 100,
  );
  const start = MapPoint(x: 50, y: 50);

  Future<(AnimalActor, FlameGame)> mount(
    WidgetTester tester, {
    MapPoint base = start,
  }) async {
    final bundle = await loadFakeArt(tester);
    final actor = AnimalActor(
      id: 'dog',
      art: bundle,
      controls: _rules,
      projection: projection,
      base: base,
      order: 3,
    );
    final game = FlameGame();
    await tester.pumpWidget(GameWidget(game: game));
    await tester.runAsync(() async {
      await game.toBeLoaded();
      await game.world.add(actor);
    });
    game.update(0);
    return (actor, game);
  }

  /// Moves the actor [speed] tiles/s to [dx], [dy] (a unit direction of the
  /// map) for [seconds] of frames of [step] seconds.
  void walk(
    AnimalActor actor,
    FlameGame game, {
    required double speed,
    required double dx,
    required double dy,
    double seconds = 1,
    double step = 0.02,
  }) {
    var left = seconds;
    while (left > 1e-9) {
      final dt = left < step ? left : step;
      actor.base = MapPoint(
        x: actor.base.x + dx * speed * dt,
        y: actor.base.y + dy * speed * dt,
      );
      game.update(dt);
      left -= dt;
    }
  }

  group('where it is', () {
    testWidgets('stands on its base, drawn by the depth of the base', (
      tester,
    ) async {
      final (actor, _) = await mount(tester);

      final screen = projection.toScreen(start);
      expect(actor.position.x, screen.x);
      expect(actor.position.y, screen.y);
      expect(actor.priority, depthPriority(base: start, order: 3));
    });

    testWidgets('moves with its base', (tester) async {
      final (actor, _) = await mount(tester);

      actor.base = const MapPoint(x: 52, y: 51);

      final screen = projection.toScreen(actor.base);
      expect(actor.position.x, screen.x);
      expect(actor.position.y, screen.y);
      expect(actor.priority, depthPriority(base: actor.base, order: 3));
    });

    testWidgets('starts at rest looking at the camera', (tester) async {
      final (actor, _) = await mount(tester);

      expect(actor.animation, 'idle');
      expect(actor.facing, AnimalFacing.s);
    });
  });

  group('what it does from how it moves', () {
    testWidgets('walks facing the way it goes', (tester) async {
      final (actor, game) = await mount(tester);

      // +x and -y of the map goes to the right of the screen.
      walk(actor, game, speed: _walk, dx: 1, dy: -1);

      expect(actor.animation, 'walk');
      expect(actor.facing, AnimalFacing.e);
    });

    testWidgets('runs when it goes at the speed of the dog', (tester) async {
      final (actor, game) = await mount(tester);

      walk(actor, game, speed: _run, dx: -1, dy: 1);

      expect(actor.animation, 'run');
      expect(actor.facing, AnimalFacing.w);
    });

    testWidgets('stops: it rests and keeps the direction it had', (
      tester,
    ) async {
      final (actor, game) = await mount(tester);
      walk(actor, game, speed: _walk, dx: 1, dy: -1);

      // Half a second of frames in which it does not move.
      walk(actor, game, speed: 0, dx: 1, dy: -1, seconds: 0.5);

      expect(actor.animation, 'idle');
      expect(actor.facing, AnimalFacing.e);
    });

    testWidgets('does not flicker when its moves come in steps', (
      tester,
    ) async {
      final (actor, game) = await mount(tester);
      final seen = <String>{};

      // The game moves the dog in steps: one frame in two it does not move.
      for (var i = 0; i < 100; i++) {
        if (i.isEven) {
          actor.base = MapPoint(
            x: actor.base.x + _walk * 0.04,
            y: actor.base.y - _walk * 0.04,
          );
        }
        game.update(0.02);
        if (i > 20) seen.add(actor.animation);
      }

      expect(seen, {'walk'});
    });

    testWidgets('a long step that is only one frame does not make it run', (
      tester,
    ) async {
      final (actor, game) = await mount(tester);

      walk(actor, game, speed: _walk, dx: 1, dy: -1, seconds: 0.5);

      expect(actor.animation, 'walk');
    });
  });

  group('the shadow', () {
    testWidgets('goes in the world, under the actor, on its feet', (
      tester,
    ) async {
      final (actor, game) = await mount(tester);

      expect(actor.shadow.parent, same(game.world));
      expect(actor.shadow.priority, lessThan(actor.priority));
      expect(actor.shadow.position, actor.position);

      actor.base = const MapPoint(x: 53, y: 49);

      expect(actor.shadow.position, actor.position);
    });

    testWidgets('is as wide as the rules say of the body of the animal', (
      tester,
    ) async {
      final (actor, _) = await mount(tester);

      // The widest frame of idle is 20 px of the atlas: 10 logical px.
      expect(actor.bodyWidth, 10);
      expect(actor.shadow.size.x, closeTo(7, 1e-9));
      expect(actor.shadow.size.y, closeTo(3.5, 1e-9));
    });

    testWidgets('does not stay in the world when the actor leaves it', (
      tester,
    ) async {
      final (actor, game) = await mount(tester);

      actor.removeFromParent();
      game.update(0);

      expect(actor.shadow.parent, isNull);
    });
  });

  group('what is out of the view', () {
    const view = Rect.fromLTWH(-100, -100, 200, 200);

    Future<Uint8List> render(WidgetTester tester, AnimalActor actor) async {
      late Uint8List pixels;
      await tester.runAsync(() async {
        pixels = await paintPixels(40, 30, (canvas) {
          canvas.translate(20, 20);
          actor.renderTree(canvas);
        });
      });
      return pixels;
    }

    testWidgets('is drawn inside the view', (tester) async {
      final (actor, _) = await mount(tester);
      actor.position.setValues(0, 0);

      actor.cull(view, marginPx: 128);

      expect(actor.culled, isFalse);
      expect(actor.shadow.visible, isTrue);
    });

    testWidgets('is not drawn outside the view and its margin', (tester) async {
      final (actor, game) = await mount(tester);
      actor.position.setValues(100 + 128 + 50, 0);

      actor.cull(view, marginPx: 128);

      expect(actor.culled, isTrue);
      expect(actor.shadow.visible, isFalse);
      expect((await render(tester, actor)).every((b) => b == 0), isTrue);
      expect(game, isNotNull);
    });

    testWidgets('is drawn on the margin: 1 tile outside the view', (
      tester,
    ) async {
      final (actor, _) = await mount(tester);
      actor.position.setValues(100 + 100, 0);

      actor.cull(view, marginPx: 128);

      expect(actor.culled, isFalse);
    });

    testWidgets('is drawn if only a part of its sprite is in the view', (
      tester,
    ) async {
      final (actor, _) = await mount(tester);
      // The pivot is 2 px outside, with no margin; its sprite is 5 px wide.
      actor.position.setValues(102, 0);

      actor.cull(view, marginPx: 0);

      expect(actor.culled, isFalse);
    });

    testWidgets('its logic goes on while it is not drawn', (tester) async {
      final (actor, game) = await mount(tester);
      actor.position.setValues(5000, 0);
      actor.cull(view, marginPx: 128);

      walk(actor, game, speed: _walk, dx: 1, dy: -1);

      expect(actor.culled, isTrue);
      expect(actor.animation, 'walk');
      expect(actor.facing, AnimalFacing.e);
    });

    testWidgets('is drawn again when it comes back', (tester) async {
      final (actor, _) = await mount(tester);
      actor.position.setValues(5000, 0);
      actor.cull(view, marginPx: 128);
      actor.position.setValues(0, 0);

      actor.cull(view, marginPx: 128);

      expect(actor.culled, isFalse);
      expect(actor.shadow.visible, isTrue);
    });
  });

  group('pause', () {
    testWidgets('a paused actor does not advance its animation', (
      tester,
    ) async {
      final (actor, game) = await mount(tester);
      walk(actor, game, speed: _walk, dx: 1, dy: -1, seconds: 0.5);
      final frame = actor.sprite.currentFrame.name;

      actor.paused = true;
      game.update(1);

      expect(actor.sprite.currentFrame.name, frame);

      actor.paused = false;
      game.update(0.2);

      expect(actor.sprite.currentFrame.name, isNot(frame));
    });

    testWidgets('a pause does not turn into a speed when it ends', (
      tester,
    ) async {
      final (actor, game) = await mount(tester);

      actor
        ..paused = true
        ..base = const MapPoint(x: 60, y: 40)
        ..resetMotion()
        ..paused = false;
      game.update(0.5);

      expect(actor.animation, 'idle');
    });
  });

  group('the silhouette', () {
    testWidgets('goes round the sprite', (tester) async {
      final (actor, _) = await mount(tester);
      late Uint8List pixels;
      await tester.runAsync(() async {
        pixels = await paintPixels(40, 30, (canvas) {
          canvas.translate(20, 20);
          actor.paintSilhouette(
            canvas,
            outset: 1,
            color: const ui.Color(0xFFD9B24A),
          );
        });
      });

      // The sprite covers x 15..25, y 15..20: the line is round it.
      expect(alphaAt(pixels, 40, 20, 17), 255);
      expect(alphaAt(pixels, 40, 14, 17), greaterThan(0));
      expect(alphaAt(pixels, 40, 20, 14), greaterThan(0));
      expect(alphaAt(pixels, 40, 5, 5), 0);
    });
  });
}
