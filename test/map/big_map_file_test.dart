import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/data/datasources/controls_rules_source.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/controls/domain/usecases/find_path.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/features/map/domain/services/polygon_geometry.dart';

import '../support/fake_asset_bundle.dart';
import '../support/map_files_check.dart';
import '../support/map_world_fixture.dart';

/// Reads the big test map from the disk and checks what the spec asks of it
/// (RF-31, RF-32): its size, its walkable zone, an obstacle that has to be
/// gone round and a narrow pass, with the use case that the game uses.
///
/// The places that the paths go through are in pixels of the screen (logical
/// ones, the file has twice as many), where the map was drawn: the first
/// barrier is at x = 3000, the second at x = 4600 with a gap of one tile of
/// height between y = 520 and y = 584.
void main() {
  final file = File('assets/tiles/$bigMapFile');

  late MapDocument document;
  late MapRules rules;
  late ControlsRules controls;
  late WorldMap world;
  late IsometricProjection projection;

  setUpAll(() async {
    document = readMapFile(file)!;
    rules = await readMapRules();
    final controlsText = File(ControlsRulesSource.assetPath).readAsStringSync();
    controls = (await ControlsRulesSource(
      bundle: FakeAssetBundle({ControlsRulesSource.assetPath: controlsText}),
    ).load()).getRight().toNullable()!;
    world = (await MapWorldFixture.load(fileName: bigMapFile)).world;
    projection = IsometricProjection.forStaggered(rules: rules);
  });

  MapPoint tile(double x, double y) =>
      projection.toMap(ScreenPoint(x: x, y: y));

  double distance(MapPoint a, MapPoint b) =>
      math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

  double lengthOf(MapPoint from, List<MapPoint> path) {
    var total = 0.0;
    var last = from;
    for (final point in path) {
      total += distance(last, point);
      last = point;
    }
    return total;
  }

  /// The height on the screen at which the path, from [from], is at [x].
  double screenHeightAt(MapPoint from, List<MapPoint> path, double x) {
    var last = projection.toScreen(from);
    for (final point in path) {
      final next = projection.toScreen(point);
      final low = math.min(last.x, next.x);
      final high = math.max(last.x, next.x);
      if (x >= low && x <= high && next.x != last.x) {
        return last.y + (next.y - last.y) * (x - last.x) / (next.x - last.x);
      }
      last = next;
    }
    fail('the path does not go by x = $x on the screen');
  }

  /// The width and the height of a PNG, read from its header.
  (int, int) pngSize(String name) {
    final bytes = File('assets/tiles/$name').readAsBytesSync();
    final data = ByteData.sublistView(Uint8List.fromList(bytes));
    return (data.getUint32(16), data.getUint32(20));
  }

  group('the file', () {
    test('is staggered along its rows, of 48 columns by 36 rows', () {
      expect(document.orientation, MapOrientation.staggered);
      expect(document.staggerAxis, MapStaggerAxis.rows);
      expect(document.widthInTiles, 48);
      expect(document.heightInTiles, 36);
    });

    test('has the tile of the file, twice the logical one', () {
      expect(document.tileWidth, rules.fileTileWidth);
      expect(document.tileHeight, rules.fileTileHeight);
    });

    test('has the four layers', () {
      expect(document.layers.map((l) => l.name), [
        'suelo',
        'objetos',
        'colisiones',
        'limites',
      ]);
    });

    test('is drawn 6208 × 1184 px', () {
      final drawing = document.drawingFor(rules)!;

      expect(drawing.width, 6208);
      expect(drawing.height, 1184);
    });

    test('has the images of the border, of the size of a tile', () {
      expect(pngSize('maleza.png'), (
        rules.fileTileWidth,
        rules.fileTileHeight,
      ));
    });

    test(
      'is made for the game (RF-32): the map of the folder that is dev only',
      () {
        expect(File('assets/tiles/$bigMapFile').existsSync(), isTrue);
        expect(
          File('pubspec.yaml').readAsStringSync(),
          matches(RegExp(r'- path: assets/tiles/\n\s+flavors:\n\s+- dev\n')),
        );
      },
    );
  });

  group('the walkable zone', () {
    test('is a rectangle that is at least the margin from every side', () {
      final zone = document.walkableRect!;
      final drawing = document.drawingFor(rules)!;
      // The drawing is in pixels of the screen and the zone in those of the
      // file: twice as many.
      final scale = rules.renderScale.toDouble();
      final margin = rules.cameraMarginPx * scale;

      expect(zone.left, greaterThanOrEqualTo(margin));
      expect(zone.top, greaterThanOrEqualTo(margin));
      expect(drawing.width * scale - zone.right, greaterThanOrEqualTo(margin));
      expect(
        drawing.height * scale - zone.bottom,
        greaterThanOrEqualTo(margin),
      );
    });

    test('leaves a border of two tiles or less on every side', () {
      final zone = document.walkableRect!;
      final drawing = document.drawingFor(rules)!;
      final scale = rules.renderScale.toDouble();
      final two = 2 * rules.fileTileWidth;

      expect(zone.left, lessThanOrEqualTo(two));
      expect(zone.top, lessThanOrEqualTo(two));
      expect(drawing.width * scale - zone.right, lessThanOrEqualTo(two));
      expect(drawing.height * scale - zone.bottom, lessThanOrEqualTo(two));
    });

    test('is at least 70 % of the map', () {
      final zone = document.walkableRect!;
      final drawing = document.drawingFor(rules)!;
      final scale = rules.renderScale.toDouble();

      final share =
          zone.width *
          zone.height /
          (drawing.width * scale * drawing.height * scale);

      expect(share, greaterThanOrEqualTo(0.7));
    });

    test('keeps the camera on ground that is drawn whole', () {
      final area = document.walkableAreaFor(rules)!;
      final drawing = document.drawingFor(rules)!;
      // The rows of a staggered map are shifted half a tile, so the edge of
      // the drawing is a zigzag: only what is half a tile (wide) or half a
      // row (high) inside it is ground in every place.
      final sideInset = rules.tileWidth / 2;
      final heightInset = rules.tileHeight / 2;
      final side = rules.cameraMarginPx;
      final height = rules.cameraMarginVerticalPx;

      expect(
        area.screenRect.left - side,
        greaterThanOrEqualTo(drawing.left + sideInset),
      );
      expect(
        area.screenRect.top - height,
        greaterThanOrEqualTo(drawing.top + heightInset),
      );
      expect(
        area.screenRect.right + side,
        lessThanOrEqualTo(drawing.right - sideInset),
      );
      expect(
        area.screenRect.bottom + height,
        lessThanOrEqualTo(drawing.bottom - heightInset),
      );
    });

    test('leaves room above for the whole height of the test player', () {
      // The player is one and a half tiles high: at the top edge of the zone
      // its head is still inside what the camera shows.
      expect(
        rules.cameraMarginVerticalPx,
        greaterThanOrEqualTo(1.5 * rules.tileHeight),
      );
    });
  });

  group('the start', () {
    test('is inside the walkable zone and free', () {
      final start = document.start!;
      final screen = projection.toScreen(start);

      expect(world.walkable!.screenRect.contains(screen), isTrue);
      expect(
        const CollisionResolver().overlaps(
          start,
          rules.testObjectRadius,
          world.blockedZones,
        ),
        isFalse,
      );
    });
  });

  group('the objects', () {
    test('are a house and trees, every one with its image', () {
      expect(document.objects.map((o) => o.name), contains('casa'));
      expect(
        document.objects.where((o) => o.name == 'arbol'),
        hasLength(greaterThan(20)),
      );
      expect(document.objects.every((o) => o.graphicId != null), isTrue);
    });

    test('are all on the map', () {
      for (final object in document.objects) {
        expect(
          world.contains(object.base),
          isTrue,
          reason: '${object.name} ${object.id}',
        );
      }
    });

    test('include trees in the border, which nobody can walk on', () {
      final zone = world.walkable!.screenRect;
      final inTheBorder = document.objects.where(
        (o) => !zone.contains(projection.toScreen(o.base)),
      );

      expect(inTheBorder.length, greaterThanOrEqualTo(10));
    });

    test('the house and the trees that block have the footprint of their '
        'shape', () {
      final withFootprint = document.objects.where((o) => o.footprint != null);

      expect(withFootprint.where((o) => o.name == 'casa'), hasLength(1));
      expect(
        withFootprint.where((o) => o.name == 'arbol').length,
        greaterThanOrEqualTo(7),
      );
      for (final object in withFootprint) {
        expect(
          document.collisions,
          contains(object.footprint),
          reason: '${object.name} ${object.id}',
        );
      }
    });

    test('a tree that is blocked by a barrier and not by its own shape has no '
        'footprint', () {
      final tree = document.objects.firstWhere((o) => o.id == 19);

      expect(tree.name, 'arbol');
      expect(tree.footprint, isNull);
    });

    test('the trees of the border have no footprint', () {
      final zone = world.walkable!.screenRect;
      final inTheBorder = document.objects.where(
        (o) => o.name == 'arbol' && !zone.contains(projection.toScreen(o.base)),
      );

      expect(inTheBorder, isNotEmpty);
      expect(inTheBorder.map((o) => o.footprint), everyElement(isNull));
    });

    test('have blocked zones: the house, trees and two barriers', () {
      expect(document.collisions.length, greaterThanOrEqualTo(8));
      expect(document.collisions.every((c) => c.points.length >= 3), isTrue);
    });
  });

  group('the places that the paths go through', () {
    NavigationGrid grid() => NavigationGrid.forMap(world, controls);

    test('are free', () {
      for (final (x, y) in const [
        (600.0, 550.0),
        (3500.0, 400.0),
        (4000.0, 300.0),
        (5400.0, 800.0),
      ]) {
        expect(grid().isPointFree(tile(x, y)), isTrue, reason: '$x $y');
      }
    });
  });

  group('a barrier that has to be gone round', () {
    test('is crossed by going round its open end, a longer way', () async {
      final from = document.start!;
      final tapped = tile(3500, 400);

      final result = await FindPath(controls)(
        FindPathParams(map: world, from: from, tapped: tapped),
      );

      final path = result.getRight().toNullable()!;
      expect(path.destination, tapped);
      expect(path.waypoints.length, greaterThan(1));
      expect(
        lengthOf(from, path.waypoints),
        greaterThan(distance(from, tapped) * 1.05),
      );
      // It goes below the barrier, which ends at y = 750 on the screen.
      final crossing = screenHeightAt(from, path.waypoints, 3048);
      expect(crossing, greaterThan(750));
    });

    test('has no way over its closed end', () async {
      final from = document.start!;
      final tapped = tile(3500, 400);

      final path = (await FindPath(controls)(
        FindPathParams(map: world, from: from, tapped: tapped),
      )).getRight().toNullable()!;

      // No segment of the path crosses the barrier above y = 750.
      var last = projection.toScreen(from);
      for (final point in path.waypoints) {
        final next = projection.toScreen(point);
        final crosses =
            (last.x < 3000 && next.x > 3096) ||
            (last.x > 3096 && next.x < 3000);
        if (crosses) {
          final y =
              last.y + (next.y - last.y) * (3048 - last.x) / (next.x - last.x);
          expect(
            y,
            greaterThan(750),
            reason: 'a segment goes through the barrier',
          );
        }
        last = next;
      }
    });
  });

  group('a narrow pass', () {
    test('is the way through the second barrier', () async {
      final from = tile(4000, 300);
      final tapped = tile(5400, 800);

      final result = await FindPath(controls)(
        FindPathParams(map: world, from: from, tapped: tapped),
      );

      final path = result.getRight().toNullable()!;
      expect(path.destination, tapped);
      // The straight line is blocked: it goes through the gap, one tile high.
      final crossing = screenHeightAt(from, path.waypoints, 4648);
      expect(crossing, inInclusiveRange(520, 584));
    });

    test(
      'is the only way: the barrier spans the whole height of the zone',
      () async {
        final from = tile(4000, 300);
        final tapped = tile(5400, 800);

        final path = (await FindPath(controls)(
          FindPathParams(map: world, from: from, tapped: tapped),
        )).getRight().toNullable()!;

        // A way that does not use the gap would have to go round, and there is
        // no room for that: it is about as long as going to the gap and out.
        expect(
          lengthOf(from, path.waypoints),
          lessThan(distance(from, tapped) * 1.6),
        );
      },
    );

    test('can be crossed in both directions', () async {
      final a = tile(4000, 700);
      final b = tile(5400, 300);

      final there = (await FindPath(controls)(
        FindPathParams(map: world, from: a, tapped: b),
      )).getRight().toNullable();
      final back = (await FindPath(controls)(
        FindPathParams(map: world, from: b, tapped: a),
      )).getRight().toNullable();

      expect(there, isNotNull);
      expect(back, isNotNull);
    });
  });

  group('the border', () {
    test('cannot be walked on: a touch in it goes inside the zone', () async {
      final grid = NavigationGrid.forMap(world, controls);

      final path = (await FindPath(controls)(
        FindPathParams(
          map: world,
          from: document.start!,
          tapped: tile(60, 600),
        ),
      )).getRight().toNullable()!;

      expect(grid.isPointFree(path.destination), isTrue);
      expect(
        world.walkable!.screenRect.contains(
          projection.toScreen(path.destination),
        ),
        isTrue,
      );
    });
  });
  group('the mushroom, which gives the action of picking up (RF-27)', () {
    MapObject mushroom() =>
        document.objects.singleWhere((o) => o.name == 'seta');

    test('is one object of the map, with its image', () {
      final object = mushroom();

      expect(object.graphicId, isNotNull);
      expect(document.missingImages, isEmpty);
      expect(File('assets/tiles/seta.png').existsSync(), isTrue);
    });

    test('has no shape of its own: it does not block', () {
      final object = mushroom();

      expect(object.footprint, isNull);
      for (final zone in world.blockedZones) {
        expect(polygonContains(zone.points, object.base), isFalse);
      }
    });

    test('is in the walkable zone, away from the blocked zones', () {
      final object = mushroom();
      final zone = world.walkable!.screenRect;

      expect(zone.contains(projection.toScreen(object.base)), isTrue);
      expect(
        NavigationGrid.forMap(world, controls).isPointFree(object.base),
        isTrue,
      );
    });

    test('can be reached from the start', () async {
      final object = mushroom();

      final result = await FindPath(controls)(
        FindPathParams(
          map: world,
          from: world.start!,
          tapped: object.base,
          tappedObjectBase: object.base,
        ),
      );

      expect(result.isRight(), isTrue);
    });

    test('is in sight of the start on a canvas of 800 × 360', () {
      final object = projection.toScreen(mushroom().base);
      final start = projection.toScreen(world.start!);

      expect((object.x - start.x).abs(), lessThan(400));
      expect((object.y - start.y).abs(), lessThan(180));
    });

    test('is the only object of its kind and the map stays valid', () {
      expect(document.objects.where((o) => o.name == 'seta'), hasLength(1));
      expect(
        world.objects.where((o) => o.name == 'seta').single.base,
        mushroom().base,
      );
    });
  });
}
