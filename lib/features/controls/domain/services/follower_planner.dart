import 'dart:math' as math;

import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/follower_plan.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

/// Decides what the test dog does to stay with the player, and nothing else.
///
/// The dog stays while it is between the nearest and the furthest distance of
/// the rules (2 and 3 tiles). When it gets out of that band it goes to the
/// middle of it (2.5 tiles), on the line from the player through the dog, and
/// it goes on until it gets there, so that it does not stop at the edge of the
/// band and set off again with the next step of the player. A goal where the
/// dog does not fit (inside a zone, outside the limits) is replaced by the
/// nearest free point.
///
/// It keeps whether the dog is going somewhere, so it is not thread safe; it
/// does not read any clock and does not move anything itself.
class FollowerPlanner {
  /// Creates the planner with the rules of the controls.
  FollowerPlanner(this._rules);

  final ControlsRules _rules;

  _Mode _mode = _Mode.resting;

  /// How near to its goal the dog has to be to be there, in tiles.
  static const double _arrival = 0.01;

  /// Forgets that the dog was going somewhere.
  void reset() => _mode = _Mode.resting;

  /// What the dog does now, with the dog at [dog] and the player at [player],
  /// on [grid].
  FollowerPlan plan({
    required MapPoint dog,
    required MapPoint player,
    required NavigationGrid grid,
  }) {
    final nearest = _rules.dogMinTiles;
    final furthest = _rules.dogMaxTiles;
    final rest = (nearest + furthest) / 2;
    final dx = dog.x - player.x;
    final dy = dog.y - player.y;
    final distance = math.sqrt(dx * dx + dy * dy);

    switch (_mode) {
      case _Mode.resting:
        if (distance > furthest) {
          _mode = _Mode.approaching;
        } else if (distance < nearest) {
          _mode = _Mode.retreating;
        } else {
          return const FollowerPlan.stay();
        }
      case _Mode.approaching:
        if (distance <= rest) return _rest();
      case _Mode.retreating:
        if (distance >= rest) return _rest();
    }

    // On the line from the player through the dog; a dog on top of the player
    // goes along `x`, always the same way.
    final (ux, uy) = distance == 0
        ? (1.0, 0.0)
        : (dx / distance, dy / distance);
    final goal = grid.nearestFreePoint(
      MapPoint(x: player.x + ux * rest, y: player.y + uy * rest),
    );
    if (goal == null) return _rest();

    final toGoal = math.sqrt(
      (goal.x - dog.x) * (goal.x - dog.x) + (goal.y - dog.y) * (goal.y - dog.y),
    );
    if (toGoal < _arrival) return _rest();
    return FollowerPlan.goTo(goal);
  }

  FollowerPlan _rest() {
    _mode = _Mode.resting;
    return const FollowerPlan.stay();
  }
}

enum _Mode { resting, approaching, retreating }
