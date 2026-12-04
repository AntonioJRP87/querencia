import 'dart:math' as math;

import 'package:querencia/features/controls/domain/entities/action_candidate.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/target_state.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

/// Chooses the object that the action button is going to act on.
///
/// An object is **in front** of the player if its nearest point is inside the
/// reach (1,5 tiles, 2 for animals and the dog) and inside the cone of the
/// direction that the player faces. Distance and cone use the same point, the
/// nearest of the footprint; when the player is inside the footprint the
/// distance is 0 and the direction does not matter. Both limits are inclusive.
///
/// Of the objects in front the nearest wins; distances that differ by less
/// than the tie are a tie, and the one lower on the screen wins. To avoid
/// blinking, the target is kept while it stays in front, unless another is
/// nearer by more than the margin, and it never changes more often than the
/// interval, also when it is lost or found.
///
/// It does not read the clock: it is given the time that has passed.
class ActionTargetFinder {
  /// Creates the finder with the rules of the action.
  const ActionTargetFinder(this._rules);

  final ActionRules _rules;

  static const double _epsilon = 1e-9;

  /// Looks for the target of the player at [player] facing [facing] (any
  /// vector, not necessarily of length 1; a zero one means that the direction
  /// is not known, and then only what the player is inside of is in front).
  /// [state] is what the last search left, and [elapsed] the time since then.
  ActionTargetResult find({
    required MapPoint player,
    required MapPoint facing,
    required List<ActionCandidate> candidates,
    required TargetState state,
    required Duration elapsed,
  }) {
    final since = state.sinceChange + elapsed;
    final inFront = _inFront(player, facing, candidates);

    final best = _best(inFront);
    final currentId = state.currentId;
    final current = currentId == null
        ? null
        : inFront.where((e) => e.candidate.id == currentId).firstOrNull;

    final String? wanted;
    if (current != null) {
      final nearerBy = best == null ? 0.0 : current.distance - best.distance;
      wanted = best != null && nearerBy > _rules.switchMarginTiles + _epsilon
          ? best.candidate.id
          : currentId;
    } else {
      wanted = best?.candidate.id;
    }

    final interval = Duration(milliseconds: _rules.minSwitchMilliseconds);
    var newId = currentId;
    var newSince = since;
    if (wanted != currentId && since >= interval) {
      newId = wanted;
      newSince = Duration.zero;
    }

    final target = newId == null
        ? null
        : candidates.where((c) => c.id == newId).firstOrNull;
    return ActionTargetResult(
      state: TargetState(currentId: newId, sinceChange: newSince),
      target: target,
    );
  }

  List<_InFront> _inFront(
    MapPoint player,
    MapPoint facing,
    List<ActionCandidate> candidates,
  ) {
    final facingLength = math.sqrt(facing.x * facing.x + facing.y * facing.y);
    final knowsDirection = facingLength > _epsilon;
    final cosHalfCone = math.cos(_rules.coneDegrees / 2 * math.pi / 180);

    final found = <_InFront>[];
    for (final candidate in candidates) {
      final nearest = candidate.footprint.nearestPoint(player);
      if (nearest == null) continue;
      final dx = nearest.x - player.x;
      final dy = nearest.y - player.y;
      final distance = math.sqrt(dx * dx + dy * dy);
      final reach = _rules.reachFor(candidate.definition.reach);
      if (distance > reach + _epsilon) continue;
      if (distance > _epsilon) {
        if (!knowsDirection) continue;
        final cosAngle =
            (dx * facing.x + dy * facing.y) / (distance * facingLength);
        if (cosAngle < cosHalfCone - _epsilon) continue;
      }
      found.add(_InFront(candidate, distance));
    }
    return found;
  }

  /// The nearest, or among those that tie with it the lowest on the screen
  /// (and then the smallest id, so the answer never depends on the order).
  _InFront? _best(List<_InFront> inFront) {
    if (inFront.isEmpty) return null;
    final nearest = inFront.map((e) => e.distance).reduce(math.min);
    final tied =
        inFront.where((e) => e.distance - nearest < _rules.tieTiles).toList()
          ..sort((a, b) {
            final byDepth = b.candidate.depth.compareTo(a.candidate.depth);
            return byDepth != 0
                ? byDepth
                : a.candidate.id.compareTo(b.candidate.id);
          });
    return tied.first;
  }
}

class _InFront {
  const _InFront(this.candidate, this.distance);

  final ActionCandidate candidate;
  final double distance;
}
