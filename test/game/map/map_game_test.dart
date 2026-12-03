import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/game/map/camera_fit.dart';
import 'package:querencia/game/map/components/map_object_component.dart';
import 'package:querencia/game/map/depth_priority.dart';
import 'package:querencia/game/map/map_game.dart';

import '../../support/map_world_fixture.dart';

void main() {
  late MapWorldFixture fixture;

  setUpAll(() async {
    fixture = await MapWorldFixture.load();
  });

  Future<MapGame> pumpGame(
    WidgetTester tester, {
    Size size = const Size(800, 360),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final game = MapGame(map: fixture.world, bundle: fixture.bundle);
    await tester.runAsync(() async {
      await tester.pumpWidget(GameWidget(game: game));
      await game.toBeLoaded();
    });
    await tester.pump();
    return game;
  }

  IsometricProjection projection() => IsometricProjection.forMap(
    rules: fixture.rules,
    heightInTiles: fixture.world.heightInTiles,
  );

  group('MapGame', () {
    testWidgets('has one component for every object of the map', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      expect(game.objectComponents, hasLength(fixture.world.objects.length));
      expect(
        game.objectComponents.map((c) => c.object.name),
        unorderedEquals(fixture.world.objects.map((o) => o.name)),
      );
    });

    testWidgets('puts each object with its bottom centre on its base', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      for (final component in game.objectComponents) {
        final expected = projection().toScreen(component.object.base);
        expect(component.anchor, Anchor.bottomCenter);
        expect(component.position.x, closeTo(expected.x, 1e-9));
        expect(component.position.y, closeTo(expected.y, 1e-9));
      }
    });

    testWidgets('draws the art at the logical size: half of the file', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      final house = game.objectComponents.firstWhere(
        (c) => c.object.name == 'casa',
      );
      final tree = game.objectComponents.firstWhere(
        (c) => c.object.name == 'arbol',
      );
      // casa.png is 512 × 512 and arbol.png 256 × 384 in the file.
      expect(house.size.x, 256);
      expect(house.size.y, 256);
      expect(tree.size.x, 128);
      expect(tree.size.y, 192);
    });

    testWidgets('the ground is behind everything', (tester) async {
      final game = await pumpGame(tester);

      expect(game.ground.priority, groundPriority);
      for (final component in game.objectComponents) {
        expect(component.priority, greaterThan(game.ground.priority));
      }
    });

    testWidgets('the objects are ordered by the depth of their base', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      for (final component in game.objectComponents) {
        expect(
          component.priority,
          depthPriority(
            base: component.object.base,
            order: component.object.order,
          ),
        );
      }
      MapObjectComponent named(String name) =>
          game.objectComponents.firstWhere((c) => c.object.name == name);
      // The tree stands at (8, 3) and the house at (6, 6): the house is nearer.
      expect(named('casa').priority, greaterThan(named('arbol').priority));
    });

    testWidgets('the ground is in the same plane as the objects', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      // The ground is as big as the rhombus of the map: (12 + 12) × 64 wide.
      expect(game.ground.size.x, 24 * 64);
      expect(game.ground.size.y, 24 * 32);
      expect(game.ground.position.x, 0);
      expect(game.ground.position.y, 0);
    });

    testWidgets('fits the camera to the whole map', (tester) async {
      final game = await pumpGame(tester);

      final fit = fitMap(
        canvasWidth: 800,
        canvasHeight: 360,
        widthInTiles: 12,
        heightInTiles: 12,
        tileWidth: 128,
        tileHeight: 64,
      );
      expect(game.camera.viewfinder.zoom, closeTo(fit.zoom, 1e-9));
      expect(game.camera.viewfinder.position.x, closeTo(fit.center.x, 1e-9));
      expect(game.camera.viewfinder.position.y, closeTo(fit.center.y, 1e-9));
      expect(game.camera.viewfinder.anchor, Anchor.center);
    });

    testWidgets('fits the camera again when the canvas changes', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      final before = game.camera.viewfinder.zoom;

      tester.view.physicalSize = const Size(1600, 720);
      await tester.pump();
      await tester.pump();

      final fit = fitMap(
        canvasWidth: 1600,
        canvasHeight: 720,
        widthInTiles: 12,
        heightInTiles: 12,
        tileWidth: 128,
        tileHeight: 64,
      );
      expect(game.camera.viewfinder.zoom, isNot(before));
      expect(game.camera.viewfinder.zoom, closeTo(fit.zoom, 1e-9));
    });
  });
}
