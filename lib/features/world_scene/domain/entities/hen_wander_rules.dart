import 'package:equatable/equatable.dart';

/// How a hen wanders: rests, walks to a free point or eats (design data
/// `world_scenes.json`).
class HenWanderRules extends Equatable {
  /// Creates the rules.
  const HenWanderRules({
    required this.restMinSeconds,
    required this.restMaxSeconds,
    required this.walkMaxTiles,
    required this.eatMinSeconds,
    required this.eatMaxSeconds,
    required this.restWeight,
    required this.walkWeight,
    required this.eatWeight,
    required this.recomputeSeconds,
    required this.separationTiles,
  });

  /// Shortest and longest rest.
  final double restMinSeconds;

  /// Longest rest.
  final double restMaxSeconds;

  /// Furthest point, in tiles, that a hen walks to.
  final double walkMaxTiles;

  /// Shortest meal.
  final double eatMinSeconds;

  /// Longest meal.
  final double eatMaxSeconds;

  /// Weight of choosing to rest next.
  final double restWeight;

  /// Weight of choosing to walk next.
  final double walkWeight;

  /// Weight of choosing to eat next.
  final double eatWeight;

  /// Least time between two recalculations of where a hen is going.
  final double recomputeSeconds;

  /// Least distance, in tiles, between the bases of two animals.
  final double separationTiles;

  @override
  List<Object?> get props => [
    restMinSeconds,
    restMaxSeconds,
    walkMaxTiles,
    eatMinSeconds,
    eatMaxSeconds,
    restWeight,
    walkWeight,
    eatWeight,
    recomputeSeconds,
    separationTiles,
  ];
}
