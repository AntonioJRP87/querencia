import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/map_path.dart';
import 'package:querencia/features/controls/domain/entities/path_failures.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/controls/domain/usecases/find_path.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/invalid_position_failure.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/entities/walkable_area.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';

void main() {
  const rules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
    cameraMarginTiles: 2,
    cameraMarginVerticalTiles: 2,
  );
  const controls = ControlsRules(
    joystickBaseDp: 112,
    joystickThumbDp: 48,
    joystickRestOpacity: 0.4,
    restZoneDp: 128,
    holdMilliseconds: 200,
    tapSlopDp: 8,
    runTiltThreshold: 0.5,
    walkTilesPerSecond: 1.6,
    runTilesPerSecond: 3.5,
    walkTiredTilesPerSecond: 0.96,
    pathCellTiles: 0.5,
    stuckSeconds: 0.5,
    dogMinTiles: 2,
    dogMaxTiles: 3,
    dogTilesPerSecond: 4,
    dogRepathSeconds: 0.5,
  );

  CollisionShape rectangle(double x1, double y1, double x2, double y2) =>
      CollisionShape(
        points: [
          MapPoint(x: x1, y: y1),
          MapPoint(x: x2, y: y1),
          MapPoint(x: x2, y: y2),
          MapPoint(x: x1, y: y2),
        ],
      );

  /// An isometric map of 12 × 12 tiles with a wall in the middle.
  final isometric = WorldMap(
    fileName: 'a.tmx',
    widthInTiles: 12,
    heightInTiles: 12,
    rules: rules,
    objects: const [],
    collisions: [rectangle(5, 2, 6, 9)],
  );

  /// A staggered map of 48 × 36 tiles, drawn 6208 × 1184 px, with a walkable
  /// zone at 128 px from the sides and a wall at the middle of the zone.
  final projection = IsometricProjection.forStaggered(rules: rules);
  MapPoint tile(double x, double y) =>
      projection.toMap(ScreenPoint(x: x, y: y));
  final staggered = WorldMap(
    fileName: 'g.tmx',
    widthInTiles: 48,
    heightInTiles: 36,
    rules: rules,
    objects: const [],
    // A wall seen as a box of 400 × 200 px at the middle of the map.
    collisions: [
      CollisionShape(
        points: [
          tile(2900, 500),
          tile(3300, 500),
          tile(3300, 700),
          tile(2900, 700),
        ],
      ),
    ],
    walkable: WalkableArea.fromScreenRect(
      const ScreenRect(left: 128, top: 128, right: 6080, bottom: 1056),
      projection,
    ),
    drawing: const ScreenRect(left: 0, top: 0, right: 6208, bottom: 1184),
  );

  FindPath useCase() => FindPath(controls);

  Future<MapPath> found(
    WorldMap map,
    MapPoint from,
    MapPoint tapped, {
    MapPoint? object,
  }) async {
    final result = await useCase()(
      FindPathParams(
        map: map,
        from: from,
        tapped: tapped,
        tappedObjectBase: object,
      ),
    );
    return result.getRight().toNullable()!;
  }

  group('a free point that can be reached', () {
    test('is the destination, with the way to it', () async {
      final path = await found(
        isometric,
        const MapPoint(x: 2, y: 5),
        const MapPoint(x: 9, y: 5),
      );

      expect(path.destination, const MapPoint(x: 9, y: 5));
      expect(path.waypoints.last, const MapPoint(x: 9, y: 5));
      expect(path.waypoints.length, greaterThan(1));
    });

    test('on a staggered map too', () async {
      final path = await found(
        staggered,
        tile(1000, 600),
        tile(5000, 800),
      );

      expect(path.destination, tile(5000, 800));
    });
  });

  group('a point that is not free', () {
    test('inside the wall goes to the nearest free point', () async {
      final path = await found(
        isometric,
        const MapPoint(x: 2, y: 5),
        const MapPoint(x: 5.2, y: 5),
      );

      expect(path.destination.x, closeTo(4.75, 1e-4));
      expect(path.destination.y, closeTo(5, 1e-4));
    });

    test(
      'in the border of a staggered map goes inside the walkable zone',
      () async {
        final grid = NavigationGrid.forMap(staggered, controls);

        // At 60 px of the left side of the drawing, in the border.
        final path = await found(staggered, tile(1000, 600), tile(60, 600));

        expect(grid.isPointFree(path.destination), isTrue);
        final screen = projection.toScreen(path.destination);
        expect(screen.x, greaterThanOrEqualTo(128));
      },
    );
  });

  group('a touch on an object', () {
    test('goes beside its base', () async {
      final path = await found(
        isometric,
        const MapPoint(x: 2, y: 5),
        const MapPoint(x: 5.5, y: 3),
        object: const MapPoint(x: 5.5, y: 9),
      );

      // The base is at the bottom edge of the wall; the nearest free point is
      // below it.
      expect(path.destination.x, closeTo(5.5, 1e-4));
      expect(path.destination.y, closeTo(9.25, 1e-4));
    });
  });

  group('a touch outside the map', () {
    test('of an isometric map is a failure of its own', () async {
      for (final point in const [
        MapPoint(x: -1, y: 5),
        MapPoint(x: 5, y: -0.01),
        MapPoint(x: 12.01, y: 5),
        MapPoint(x: 5, y: 13),
      ]) {
        final result = await useCase()(
          FindPathParams(
            map: isometric,
            from: const MapPoint(x: 2, y: 5),
            tapped: point,
          ),
        );

        expect(result.getLeft().toNullable(), OutsideMapFailure(point));
      }
    });

    test('the corners of the map are inside it', () async {
      for (final point in const [
        MapPoint.zero,
        MapPoint(x: 12, y: 12),
        MapPoint(x: 12, y: 0),
        MapPoint(x: 0, y: 12),
      ]) {
        final result = await useCase()(
          FindPathParams(
            map: isometric,
            from: const MapPoint(x: 2, y: 5),
            tapped: point,
          ),
        );

        expect(result.isRight(), isTrue, reason: '$point');
      }
    });

    test('of a staggered map is the one beyond its drawing', () async {
      for (final (x, y) in const [
        (-50.0, 600.0),
        (6300.0, 600.0),
        (3000.0, -20.0),
        (3000.0, 1300.0),
      ]) {
        final tapped = tile(x, y);
        final result = await useCase()(
          FindPathParams(
            map: staggered,
            from: tile(1000, 600),
            tapped: tapped,
          ),
        );

        expect(
          result.getLeft().toNullable(),
          OutsideMapFailure(tapped),
          reason: '$x $y',
        );
      }
    });

    test(
      'is not a failure if it is in the border but inside the drawing',
      () async {
        final result = await useCase()(
          FindPathParams(
            map: staggered,
            from: tile(1000, 600),
            tapped: tile(10, 10),
          ),
        );

        expect(result.isRight(), isTrue);
      },
    );
  });

  group('a point that is not a number', () {
    test('is an invalid position', () async {
      for (final point in const [
        MapPoint(x: double.nan, y: 1),
        MapPoint(x: 1, y: double.infinity),
      ]) {
        final tapped = await useCase()(
          FindPathParams(
            map: isometric,
            from: const MapPoint(x: 2, y: 5),
            tapped: point,
          ),
        );
        final from = await useCase()(
          FindPathParams(
            map: isometric,
            from: point,
            tapped: const MapPoint(x: 2, y: 5),
          ),
        );

        expect(tapped.getLeft().toNullable(), InvalidPositionFailure(point));
        expect(from.getLeft().toNullable(), InvalidPositionFailure(point));
      }
    });
  });

  group('with no way', () {
    test('from a point that is outside the map there is none', () async {
      const from = MapPoint(x: -3, y: 5);

      final result = await useCase()(
        FindPathParams(
          map: isometric,
          from: from,
          tapped: const MapPoint(x: 9, y: 5),
        ),
      );

      expect(
        result.getLeft().toNullable(),
        const NoPathFailure(
          from: from,
          tapped: MapPoint(x: 9, y: 5),
        ),
      );
    });
  });

  group('the grid of a map', () {
    test('is made again for another map', () async {
      final useCase = FindPath(controls);
      const from = MapPoint(x: 2, y: 5);
      const tapped = MapPoint(x: 9, y: 5);

      final withWall = await useCase(
        FindPathParams(map: isometric, from: from, tapped: tapped),
      );
      final withoutWall = await useCase(
        FindPathParams(
          map: isometric.copyWith(collisions: const []),
          from: from,
          tapped: tapped,
        ),
      );
      final again = await useCase(
        FindPathParams(map: isometric, from: from, tapped: tapped),
      );

      expect(withoutWall.getRight().toNullable()!.waypoints, [tapped]);
      expect(
        withWall.getRight().toNullable()!.waypoints.length,
        greaterThan(1),
      );
      expect(again, withWall);
    });

    test('is the same for the same map, asked twice', () async {
      final useCase = FindPath(controls);
      final first = await useCase(
        FindPathParams(
          map: isometric,
          from: const MapPoint(x: 2, y: 5),
          tapped: const MapPoint(x: 9, y: 2),
        ),
      );
      final second = await useCase(
        FindPathParams(
          map: isometric,
          from: const MapPoint(x: 2, y: 5),
          tapped: const MapPoint(x: 9, y: 2),
        ),
      );

      expect(first, second);
    });
  });

  group('the destination', () {
    test('is never in a zone, wherever the touch is', () async {
      final grid = NavigationGrid.forMap(isometric, controls);
      final random = math.Random(5);
      var checked = 0;
      for (var i = 0; i < 200; i++) {
        final tapped = MapPoint(
          x: random.nextDouble() * 12,
          y: random.nextDouble() * 12,
        );

        final result = await useCase()(
          FindPathParams(
            map: isometric,
            from: const MapPoint(x: 2, y: 5),
            tapped: tapped,
          ),
        );

        final path = result.getRight().toNullable()!;
        expect(grid.isPointFree(path.destination), isTrue, reason: '$tapped');
        checked++;
      }
      expect(checked, 200);
    });

    test('is the touch itself when the point is free and has a way', () async {
      final random = math.Random(6);
      var exact = 0;
      for (var i = 0; i < 100; i++) {
        final tapped = MapPoint(
          x: 0.3 + random.nextDouble() * 11.4,
          y: 0.3 + random.nextDouble() * 11.4,
        );
        final grid = NavigationGrid.forMap(isometric, controls);
        if (!grid.isPointFree(tapped)) continue;

        final path = await found(isometric, const MapPoint(x: 2, y: 5), tapped);

        expect(path.destination, tapped);
        exact++;
      }
      expect(exact, greaterThan(40));
    });
  });

  group('MapPath', () {
    test('compare by value', () {
      const path = MapPath(
        waypoints: [MapPoint(x: 1, y: 2)],
        destination: MapPoint(x: 1, y: 2),
      );

      expect(path, path.copyWith());
      expect(path, isNot(path.copyWith(waypoints: const [])));
    });
  });

  group('the failures', () {
    test('compare by value and say what happened', () {
      expect(
        const OutsideMapFailure(MapPoint(x: 1, y: 2)),
        const OutsideMapFailure(MapPoint(x: 1, y: 2)),
      );
      expect(
        const OutsideMapFailure(MapPoint(x: 1, y: 2)),
        isNot(const OutsideMapFailure(MapPoint(x: 2, y: 1))),
      );
      expect(
        const NoPathFailure(
          from: MapPoint(x: 1, y: 2),
          tapped: MapPoint(x: 3, y: 4),
        ).message,
        isNotEmpty,
      );
    });
  });
}
