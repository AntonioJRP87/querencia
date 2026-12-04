import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/game/map/camera_fit.dart';
import 'package:querencia/game/map/depth_priority.dart';
import 'package:querencia/game/map/map_game.dart';
import 'package:tiled/tiled.dart' as tiled;

import '../../support/map_files_check.dart';
import '../../support/map_world_fixture.dart';

/// The game with the big map, which is staggered: a rectangle on the screen
/// instead of a rhombus. The ground is drawn by the same component as the
/// isometric one, and a tile has to be where the projection of the logic says.
void main() {
  late MapWorldFixture fixture;
  late MapRules rules;
  late IsometricProjection projection;

  setUpAll(() async {
    fixture = await MapWorldFixture.load(fileName: bigMapFile);
    rules = fixture.rules;
    projection = IsometricProjection.forStaggered(rules: rules);
  });

  Future<MapGame> pumpGame(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 360)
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

  /// The colour of the pixel at (x, y) of [image], as `(r, g, b)`.
  Future<(int, int, int)> pixelOf(ui.Image image, int x, int y) async {
    final data = (await image.toByteData())!;
    final index = (y * image.width + x) * 4;
    return (
      data.getUint8(index),
      data.getUint8(index + 1),
      data.getUint8(index + 2),
    );
  }

  /// What the game draws, with the camera at [centre] and a zoom of 1.
  Future<ui.Image> snapshot(MapGame game, ScreenPoint centre) {
    game.camera.viewfinder
      ..zoom = 1
      ..position = Vector2(centre.x, centre.y);
    final recorder = ui.PictureRecorder();
    game.render(Canvas(recorder));
    return recorder.endRecording().toImage(800, 360);
  }

  Future<ui.Image> decodeFile(String path) async {
    final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
    return (await codec.getNextFrame()).image;
  }

  int distance((int, int, int) a, (int, int, int) b) =>
      (a.$1 - b.$1).abs() + (a.$2 - b.$2).abs() + (a.$3 - b.$3).abs();

  /// The tile that Tiled puts at [column] and [row], as the gid of the layer.
  int gidAt(MapGame game, int column, int row) {
    final layer =
        game.ground.tileMap.map.layerByName('suelo') as tiled.TileLayer;
    return layer.tileData![row][column].tile;
  }

  /// The centre of the tile at [column] and [row], on the screen, in logical
  /// pixels: the tiles are a tile wide, the rows half a tile high and the odd
  /// rows are shifted half a tile to the right.
  ScreenPoint centreOfTile(int column, int row) => ScreenPoint(
    x: (column + 0.5 + (row.isOdd ? 0.5 : 0)) * rules.tileWidth,
    y: (row + 1) * rules.tileHeight / 2,
  );

  group('the staggered ground', () {
    testWidgets('is as big as the drawing of the map: 6208 × 1184 px', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      expect(game.ground.size.x, 6208);
      expect(game.ground.size.y, 1184);
      expect(game.ground.position.x, 0);
      expect(game.ground.position.y, 0);
    });

    testWidgets('is the same size as the drawing that the map says', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      final drawing = fixture.world.drawing!;
      expect(game.ground.size.x, drawing.width);
      expect(game.ground.size.y, drawing.height);
    });

    testWidgets('is behind everything', (tester) async {
      final game = await pumpGame(tester);

      expect(game.ground.priority, groundPriority);
    });

    testWidgets('has its tiles where the projection puts them: a grass tile', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      final grassA = await tester.runAsync(
        () => decodeFile('assets/tiles/suelo.png'),
      );
      final colourA = await tester.runAsync(() => pixelOf(grassA!, 128, 64));
      final colourB = await tester.runAsync(() => pixelOf(grassA!, 384, 64));

      // The tile (10, 10) is in the zone and is the first kind of grass, and
      // the tile (10, 11), an odd row, which is shifted, the second one.
      expect(gidAt(game, 10, 10), 1);
      expect(gidAt(game, 10, 11), 2);
      final first = await tester.runAsync(() async {
        return pixelOf(await snapshot(game, centreOfTile(10, 10)), 400, 180);
      });
      final second = await tester.runAsync(() async {
        return pixelOf(await snapshot(game, centreOfTile(10, 11)), 400, 180);
      });

      expect(distance(first!, colourA!), lessThan(12));
      expect(distance(second!, colourB!), lessThan(12));
    });

    testWidgets('has its tiles where the projection puts them: the border', (
      tester,
    ) async {
      final game = await pumpGame(tester);
      final grass = await tester.runAsync(
        () => decodeFile('assets/tiles/suelo.png'),
      );
      final grassColour = await tester.runAsync(() => pixelOf(grass!, 128, 64));

      // The tile (10, 0) is in the top border: undergrowth, darker than grass.
      expect(gidAt(game, 10, 0), 3);
      final border = await tester.runAsync(() async {
        return pixelOf(await snapshot(game, centreOfTile(10, 0)), 400, 180);
      });

      expect(border!.$2, lessThan(grassColour!.$2 - 10));
    });

    testWidgets('puts a point of the map on the centre of its tile', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      // The tile (5, 7) has its centre at (5.5 + 0.5, 8) tiles.
      final centre = centreOfTile(5, 7);
      final point = projection.toMap(centre);
      final back = projection.toScreen(point);
      expect(back.x, closeTo(centre.x, 1e-9));
      expect(back.y, closeTo(centre.y, 1e-9));
      // And the game draws a tile of the ground there.
      expect(gidAt(game, 5, 7), anyOf(1, 2));
    });
  });

  group('the objects of a staggered map', () {
    testWidgets('are seen where the file puts them, at half the pixels', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      final house = game.objectComponents.firstWhere(
        (c) => c.object.name == 'casa',
      );
      // The house is at (3000, 1400) px of the file: (1500, 700) of the screen.
      expect(house.position.x, closeTo(1500, 1e-6));
      expect(house.position.y, closeTo(700, 1e-6));
      expect(house.anchor, Anchor.bottomCenter);
    });

    testWidgets('have all their base on the projection of the staggered map', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      for (final component in game.objectComponents) {
        final expected = projection.toScreen(component.object.base);
        expect(component.position.x, closeTo(expected.x, 1e-9));
        expect(component.position.y, closeTo(expected.y, 1e-9));
      }
    });

    testWidgets('have the art at the logical size: half of the file', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      final house = game.objectComponents.firstWhere(
        (c) => c.object.name == 'casa',
      );
      expect(house.size.x, 256);
      expect(house.size.y, 256);
    });

    testWidgets('are ordered by the depth of their base', (tester) async {
      final game = await pumpGame(tester);

      for (final component in game.objectComponents) {
        expect(
          component.priority,
          depthPriority(
            base: component.object.base,
            order: component.object.order,
          ),
        );
        expect(component.priority, greaterThan(game.ground.priority));
      }
    });

    testWidgets('are all of them, one component each', (tester) async {
      final game = await pumpGame(tester);

      expect(game.objectComponents, hasLength(fixture.world.objects.length));
    });
  });

  group('the camera of a staggered map', () {
    testWidgets('shows the whole drawing', (tester) async {
      final game = await pumpGame(tester);

      final fit = fitDrawing(
        canvasWidth: 800,
        canvasHeight: 360,
        drawingWidth: 6208,
        drawingHeight: 1184,
      );
      expect(game.camera.viewfinder.zoom, closeTo(fit.zoom, 1e-6));
      expect(game.camera.viewfinder.position.x, closeTo(3104, 1e-9));
      expect(game.camera.viewfinder.position.y, closeTo(592, 1e-9));
    });

    testWidgets('fits again when the canvas changes', (tester) async {
      final game = await pumpGame(tester);

      tester.view.physicalSize = const Size(840, 360);
      await tester.pump();

      final fit = fitDrawing(
        canvasWidth: 840,
        canvasHeight: 360,
        drawingWidth: 6208,
        drawingHeight: 1184,
      );
      expect(game.camera.viewfinder.zoom, closeTo(fit.zoom, 1e-6));
    });
  });

  group('the test object on a staggered map', () {
    testWidgets('starts at the start of the map, with its base on it', (
      tester,
    ) async {
      final game = await pumpGame(tester);

      expect(game.testObject.base, fixture.world.start);
      final expected = projection.toScreen(fixture.world.start!);
      expect(game.testObject.position.x, closeTo(expected.x, 1e-9));
      expect(game.testObject.position.y, closeTo(expected.y, 1e-9));
    });

    testWidgets('does not leave the walkable zone', (tester) async {
      final game = await pumpGame(tester);

      await tester.runAsync(() async {
        await game.dragTestObjectTo(
          projection.toMap(const ScreenPoint(x: -5000, y: -5000)),
        );
      });

      final screen = projection.toScreen(game.testObject.base);
      expect(fixture.world.walkable!.screenRect.contains(screen), isTrue);
    });
  });
}
