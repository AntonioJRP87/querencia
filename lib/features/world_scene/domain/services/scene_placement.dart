import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';

/// The animals that were placed and whether they are all the ones that were
/// asked for.
class PlacedAnimals extends Equatable {
  /// Creates the result.
  const PlacedAnimals({required this.points, required this.requested});

  /// Where each animal is, in tiles.
  final List<MapPoint> points;

  /// How many were asked for.
  final int requested;

  /// Whether every animal that was asked for has a place.
  bool get complete => points.length == requested;

  @override
  List<Object?> get props => [points, requested];
}

/// Finds where the hens of a scene appear: on free cells of the walkable
/// zone, apart from each other and from what is already there (the player and
/// the dog), the same places for the same seed (spec 008, RF-17, RF-19).
class ScenePlacement {
  /// Creates the rule.
  const ScenePlacement();

  /// Places [count] hens (from 0 to the most a scene admits) on the free
  /// cells of [grid], with [separationTiles] between any two and from each
  /// point of [occupied], in the order that [seed] gives.
  ///
  /// With [around] and [radiusTiles], only the cells within that distance of
  /// the point are used (for a scene that has to be all in view). If there is
  /// no room for all of them it places the ones that fit and the result is
  /// not [PlacedAnimals.complete]: whoever asks says so.
  PlacedAnimals place({
    required NavigationGrid grid,
    required int count,
    required int seed,
    required double separationTiles,
    List<MapPoint> occupied = const [],
    MapPoint? around,
    double? radiusTiles,
  }) {
    if (count < 0 || count > SceneSpec.maxHens) {
      throw ArgumentError.value(
        count,
        'count',
        'must be from 0 to ${SceneSpec.maxHens}',
      );
    }
    final limit = radiusTiles == null ? null : radiusTiles * radiusTiles;
    final cells = <MapPoint>[];
    for (var row = 0; row < grid.rows; row++) {
      for (var column = 0; column < grid.columns; column++) {
        if (!grid.isFree(column, row)) continue;
        final centre = grid.centerOf(column, row);
        if (around != null && limit != null) {
          if (_squared(centre, around) > limit) continue;
        }
        cells.add(centre);
      }
    }

    final random = math.Random(seed);
    for (var i = cells.length - 1; i > 0; i--) {
      final j = random.nextInt(i + 1);
      final swap = cells[i];
      cells[i] = cells[j];
      cells[j] = swap;
    }

    final minimum = separationTiles * separationTiles;
    final placed = <MapPoint>[];
    for (final cell in cells) {
      if (placed.length == count) break;
      final clear =
          occupied.every((other) => _squared(cell, other) >= minimum) &&
          placed.every((other) => _squared(cell, other) >= minimum);
      if (clear) placed.add(cell);
    }
    return PlacedAnimals(points: placed, requested: count);
  }

  static double _squared(MapPoint a, MapPoint b) {
    final dx = a.x - b.x;
    final dy = a.y - b.y;
    return dx * dx + dy * dy;
  }
}
