import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';
import 'package:querencia/features/world_scene/domain/services/scene_placement.dart';

CollisionShape rectangle(double x1, double y1, double x2, double y2) =>
    CollisionShape(
      points: [
        MapPoint(x: x1, y: y1),
        MapPoint(x: x2, y: y1),
        MapPoint(x: x2, y: y2),
        MapPoint(x: x1, y: y2),
      ],
    );

NavigationGrid gridOf({
  double size = 20,
  List<CollisionShape> shapes = const [],
}) => NavigationGrid(
  bounds: MapBounds(x0: 0, y0: 0, x1: size, y1: size),
  cellSize: 0.5,
  radius: 0.25,
  shapes: shapes,
);

double distance(MapPoint a, MapPoint b) =>
    math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));

void main() {
  const placement = ScenePlacement();

  PlacedAnimals place(
    NavigationGrid grid, {
    int count = 10,
    int seed = 1,
    List<MapPoint> occupied = const [],
    MapPoint? around,
    double? radius,
  }) => placement.place(
    grid: grid,
    count: count,
    seed: seed,
    separationTiles: 0.5,
    occupied: occupied,
    around: around,
    radiusTiles: radius,
  );

  test('puts the number of hens that it is asked for', () {
    final grid = gridOf();
    for (final count in [0, 1, 10, 29]) {
      final result = place(grid, count: count);
      expect(result.points, hasLength(count), reason: '$count');
      expect(result.complete, isTrue);
    }
  });

  test('every hen is on a free cell of the grid', () {
    final grid = gridOf(shapes: [rectangle(5, 5, 15, 15)]);
    final result = place(grid, count: 29, seed: 4);

    expect(result.points, hasLength(29));
    for (final point in result.points) {
      expect(grid.isPointFree(point), isTrue, reason: '$point');
      final cell = grid.cellOf(point)!;
      expect(grid.isFree(cell.$1, cell.$2), isTrue);
    }
  });

  test('no two hens are nearer than the separation', () {
    final result = place(gridOf(size: 8), count: 29, seed: 9);

    for (var i = 0; i < result.points.length; i++) {
      for (var j = i + 1; j < result.points.length; j++) {
        expect(
          distance(result.points[i], result.points[j]),
          greaterThanOrEqualTo(0.5),
        );
      }
    }
  });

  test('no hen is on the dog or the player, or nearer than the separation', () {
    const player = MapPoint(x: 3, y: 3);
    const dog = MapPoint(x: 4, y: 3);
    final result = place(
      gridOf(size: 6),
      count: 29,
      seed: 2,
      occupied: const [player, dog],
    );

    expect(result.points, hasLength(29));
    for (final point in result.points) {
      expect(distance(point, player), greaterThanOrEqualTo(0.5));
      expect(distance(point, dog), greaterThanOrEqualTo(0.5));
    }
  });

  test('the same seed gives the same hens, another seed gives others', () {
    final grid = gridOf();
    final a = place(grid, seed: 5);
    final b = place(grid, seed: 5);
    final c = place(grid, seed: 6);

    expect(a.points, b.points);
    expect(a.points, isNot(c.points));
  });

  test('they can be kept near a point, for a scene that is all in view', () {
    const centre = MapPoint(x: 10, y: 10);
    final result = place(
      gridOf(),
      count: 29,
      seed: 3,
      around: centre,
      radius: 4,
    );

    expect(result.points, hasLength(29));
    for (final point in result.points) {
      expect(distance(point, centre), lessThanOrEqualTo(4));
    }
  });

  test('if there is not room for all, it places the ones that fit', () {
    // A 2 × 2 tile room with 0.5 tile cells has 16 cells, and the separation
    // of 0.5 tiles lets about that many hens in at the most.
    final result = place(gridOf(size: 2), count: 29);

    expect(result.points.length, lessThan(29));
    expect(result.points, isNotEmpty);
    expect(result.complete, isFalse);
    expect(result.requested, 29);
  });

  test('with no free cell, it places none and says it is not complete', () {
    final grid = gridOf(size: 4, shapes: [rectangle(-1, -1, 5, 5)]);
    final result = place(grid, count: 3);

    expect(result.points, isEmpty);
    expect(result.complete, isFalse);
  });

  test('a number of hens that a scene cannot have is a programming error', () {
    final grid = gridOf();
    expect(() => place(grid, count: -1), throwsArgumentError);
    expect(
      () => place(grid, count: SceneSpec.maxHens + 1),
      throwsArgumentError,
    );
  });
}
