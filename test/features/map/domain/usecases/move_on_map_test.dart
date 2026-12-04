import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/invalid_position_failure.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/entities/walkable_area.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/features/map/domain/usecases/move_on_map.dart';

void main() {
  const rules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
    cameraMarginTiles: 2,
    cameraMarginVerticalTiles: 2,
  );

  const wall = CollisionShape(
    points: [
      MapPoint(x: 4, y: 4),
      MapPoint(x: 6, y: 4),
      MapPoint(x: 6, y: 6),
      MapPoint(x: 4, y: 6),
    ],
  );

  const map = WorldMap(
    fileName: 'mapa_prueba.tmx',
    widthInTiles: 12,
    heightInTiles: 12,
    rules: rules,
    objects: [],
    collisions: [wall],
  );

  const move = MoveOnMap();

  Future<Either<Failure, MapPoint>> run(
    MapPoint from,
    MapPoint to, {
    WorldMap world = map,
  }) => move(MoveParams(map: world, from: from, to: to));

  MapPoint? point(Either<Failure, MapPoint> result) =>
      result.getRight().toNullable();

  Matcher at(double x, double y) => predicate<MapPoint?>(
    (p) => p != null && (p.x - x).abs() < 1e-4 && (p.y - y).abs() < 1e-4,
    'is near ($x, $y)',
  );

  test('moves to the target when nothing is in the way', () async {
    final result = await run(
      const MapPoint(x: 1, y: 1),
      const MapPoint(x: 3, y: 2),
    );

    expect(point(result), at(3, 2));
  });

  test('stops at a blocked zone', () async {
    final result = await run(
      const MapPoint(x: 2, y: 5),
      const MapPoint(x: 5, y: 5),
    );

    expect(point(result), at(3.75, 5));
  });

  test('a map without blocked zones only has its limits', () async {
    final result = await run(
      const MapPoint(x: 10, y: 5),
      const MapPoint(x: 30, y: 5),
      world: map.copyWith(collisions: const []),
    );

    expect(point(result), at(11.75, 5));
  });

  test('uses the size of the map, not a fixed one', () async {
    final result = await run(
      const MapPoint(x: 5, y: 5),
      const MapPoint(x: 30, y: 30),
      world: map.copyWith(
        widthInTiles: 8,
        heightInTiles: 6,
        collisions: const [],
      ),
    );

    expect(point(result), at(7.75, 5.75));
  });

  test('the base of the object comes from the rules of the map', () async {
    final result = await run(
      const MapPoint(x: 2, y: 5),
      const MapPoint(x: 5, y: 5),
      world: map.copyWith(rules: rules.copyWith(testObjectBaseTiles: 1)),
    );

    // A base of one tile has a radius of 0.5.
    expect(point(result), at(3.5, 5));
  });

  group('a position that is not a number', () {
    test('the start gives a failure', () async {
      final result = await run(
        const MapPoint(x: double.nan, y: 1),
        const MapPoint(x: 3, y: 2),
      );

      expect(result.getLeft().toNullable(), isA<InvalidPositionFailure>());
    });

    test('the target gives a failure', () async {
      final result = await run(
        const MapPoint(x: 1, y: 1),
        const MapPoint(x: 3, y: double.infinity),
      );

      expect(result.getLeft().toNullable(), isA<InvalidPositionFailure>());
    });

    test('and nothing is moved', () async {
      final result = await run(
        const MapPoint(x: 1, y: double.nan),
        const MapPoint(x: 3, y: 2),
      );

      expect(point(result), isNull);
    });
  });

  group('on a map with a walkable zone', () {
    final area = WalkableArea.fromScreenRect(
      const ScreenRect(left: 0, top: 0, right: 1280, bottom: 640),
      IsometricProjection.forStaggered(rules: rules),
    );
    final zoned = map.copyWith(walkable: area, collisions: []);

    test('stays inside the zone: stops at its slanting edge', () async {
      final result = await run(
        const MapPoint(x: 10, y: 0),
        const MapPoint(x: 30, y: 0),
        world: zoned,
      );

      final end = point(result)!;
      expect(end.x, inInclusiveRange(19.6, 19.6465));
      expect(end.y, closeTo(0, 1e-6));
    });

    test('also stops at the collisions of the file', () async {
      final withWall = zoned.copyWith(
        collisions: const [
          CollisionShape(
            points: [
              MapPoint(x: 12, y: -1),
              MapPoint(x: 13, y: -1),
              MapPoint(x: 13, y: 1),
              MapPoint(x: 12, y: 1),
            ],
          ),
        ],
      );

      final result = await run(
        const MapPoint(x: 10, y: 0),
        const MapPoint(x: 18, y: 0),
        world: withWall,
      );

      expect(point(result), at(11.75, 0));
    });

    test('moves freely inside it', () async {
      final result = await run(
        const MapPoint(x: 10, y: 0),
        const MapPoint(x: 12, y: 3),
        world: zoned,
      );

      expect(point(result), at(12, 3));
    });

    test('a map without a zone is limited by its size, as before', () async {
      final result = await run(
        const MapPoint(x: 10, y: 10),
        const MapPoint(x: 30, y: 10),
      );

      expect(point(result), at(11.75, 10));
    });
  });
}
