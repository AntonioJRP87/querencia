import 'package:equatable/equatable.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

/// An animal whose place in the drawing order is to be decided: its [id] and
/// the [base] of its feet on the map.
class DepthEntry extends Equatable {
  /// Creates the entry.
  const DepthEntry({required this.id, required this.base});

  /// Id of the animal.
  final String id;

  /// Where its feet are, in tiles.
  final MapPoint base;

  @override
  List<Object?> get props => [id, base];
}

/// The order in which animals are drawn, by the rule of the map (spec 003):
/// the nearer to the camera (the higher `x + y` of the base), the more in
/// front. On a tie, the animal with the higher `x` goes in front and, if that
/// is a tie too, the one with the higher id, so the order is always the same
/// whatever the order of the list (spec 008, RF-8).
///
/// The game turns the rank of the tie into the last part of its drawing
/// priority (`depthPriority`), which has the same height step.
class AnimalDepth {
  /// Creates the rule.
  const AnimalDepth();

  /// How many steps of height there are in one tile; the same as the drawing
  /// priority of the map.
  static const int stepsPerTile = 1000;

  /// The step of height of [base]: two animals in the same step tie.
  static int heightStep(MapPoint base) =>
      ((base.x + base.y) * stepsPerTile).round();

  /// The rank of each animal among the ones that tie with it (0 for the one
  /// that goes behind), by id. An animal that ties with none has rank 0.
  ///
  /// Throws an [ArgumentError] for a repeated id or a base that is not a
  /// number: they are programming errors.
  Map<String, int> tieRanks(List<DepthEntry> entries) {
    final steps = <String, int>{};
    for (final entry in entries) {
      if (!entry.base.x.isFinite || !entry.base.y.isFinite) {
        throw ArgumentError.value(entry.base, 'base', 'is not a number');
      }
      if (steps.containsKey(entry.id)) {
        throw ArgumentError.value(entry.id, 'id', 'is repeated');
      }
      steps[entry.id] = heightStep(entry.base);
    }
    final sorted = [...entries]
      ..sort((a, b) {
        final byStep = steps[a.id]!.compareTo(steps[b.id]!);
        if (byStep != 0) return byStep;
        final byX = a.base.x.compareTo(b.base.x);
        return byX != 0 ? byX : a.id.compareTo(b.id);
      });

    final ranks = <String, int>{};
    int? lastStep;
    var rank = 0;
    for (final entry in sorted) {
      final step = steps[entry.id]!;
      rank = step == lastStep ? rank + 1 : 0;
      lastStep = step;
      ranks[entry.id] = rank;
    }
    return ranks;
  }
}
