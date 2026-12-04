import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/action_candidate.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/footprint.dart';
import 'package:querencia/features/controls/domain/entities/target_state.dart';
import 'package:querencia/features/controls/domain/services/action_target_finder.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

void main() {
  const rules = ActionRules(
    reachTiles: 1.5,
    animalReachTiles: 2,
    coneDegrees: 90,
    switchMarginTiles: 0.25,
    tieTiles: 0.05,
    minSwitchMilliseconds: 150,
    footprintRadiusTiles: 0.5,
    facingMinTilt: 0.1,
    holeDp: 96,
    buttonDp: 88,
    pressMilliseconds: 80,
    blinkMilliseconds: 150,
    contourDp: 2,
    idleOpacity: 0.5,
    useAction: ActionLabel(id: 'use', textKey: 'actionUse'),
    actions: [],
  );
  const finder = ActionTargetFinder(rules);

  const player = MapPoint(x: 10, y: 10);
  // Looking towards +x.
  const east = MapPoint(x: 1, y: 0);
  const interval = Duration(milliseconds: 150);
  final fresh = TargetState.initial(interval);

  const object = ActionDefinition(
    objectName: 'casa',
    id: 'enter',
    textKey: 'actionEnter',
    reach: ActionReach.object,
  );
  const animal = ActionDefinition(
    objectName: 'perro',
    id: 'pet',
    textKey: 'actionPet',
    reach: ActionReach.animal,
  );

  /// A candidate that is a point (a circle with no radius) at [x] tiles to the
  /// east and [y] to the south of the player, so its distance is easy to say.
  ActionCandidate at(
    String id,
    double x,
    double y, {
    ActionDefinition definition = object,
    double radius = 0,
    double depth = 0,
  }) => ActionCandidate(
    id: id,
    definition: definition,
    footprint: Footprint.circle(
      centre: MapPoint(x: player.x + x, y: player.y + y),
      radius: radius,
    ),
    depth: depth,
  );

  ActionTargetResult find(
    List<ActionCandidate> candidates, {
    TargetState? state,
    Duration elapsed = Duration.zero,
    MapPoint facing = east,
    MapPoint from = player,
  }) => finder.find(
    player: from,
    facing: facing,
    candidates: candidates,
    state: state ?? fresh,
    elapsed: elapsed,
  );

  group('the start', () {
    test('with no candidates there is no target', () {
      final result = find(const []);

      expect(result.target, isNull);
      expect(result.state.currentId, isNull);
    });

    test('the first target is chosen at once', () {
      final result = find([at('a', 1, 0)]);

      expect(result.target!.id, 'a');
      expect(result.state.currentId, 'a');
      expect(result.state.sinceChange, Duration.zero);
    });

    test('the initial state is ready to change at once', () {
      expect(TargetState.initial(interval).sinceChange, interval);
      expect(TargetState.initial(interval).currentId, isNull);
    });
  });

  group('the reach', () {
    test('1,5 tiles to the nearest point of the footprint is inside', () {
      // The centre is at 2 and the radius is 0,5.
      final result = find([at('a', 2, 0, radius: 0.5)]);

      expect(result.target?.id, 'a');
    });

    test('just beyond 1,5 tiles is outside', () {
      final result = find([at('a', 2.01, 0, radius: 0.5)]);

      expect(result.target, isNull);
    });

    test('an animal reaches 2 tiles, and not a hundredth more', () {
      final inside = find([
        at('dog', 2.5, 0, definition: animal, radius: 0.5),
      ]);
      final outside = find([
        at('dog', 2.51, 0, definition: animal, radius: 0.5),
      ]);

      expect(inside.target?.id, 'dog');
      expect(outside.target, isNull);
    });

    test('an object does not reach as far as an animal does', () {
      final result = find([at('a', 2.4, 0)]);

      expect(result.target, isNull);
    });

    test('the distance is to the nearest point of a polygon, not its base', () {
      const house = ActionCandidate(
        id: 'house',
        definition: object,
        footprint: Footprint.polygon(
          points: [
            MapPoint(x: 11, y: 8),
            MapPoint(x: 15, y: 8),
            MapPoint(x: 15, y: 12),
            MapPoint(x: 11, y: 12),
          ],
        ),
        depth: 0,
      );

      expect(find(const [house]).target?.id, 'house');
    });
  });

  group('the cone', () {
    ActionCandidate atAngle(double degrees, {double distance = 1}) {
      final radians = degrees * math.pi / 180;
      return at(
        'a',
        distance * math.cos(radians),
        distance * math.sin(radians),
      );
    }

    test('straight ahead is inside', () {
      expect(find([atAngle(0)]).target, isNotNull);
    });

    test('45 degrees to either side is inside (inclusive)', () {
      expect(find([atAngle(45)]).target, isNotNull);
      expect(find([atAngle(-45)]).target, isNotNull);
    });

    test('45,1 degrees to either side is outside', () {
      expect(find([atAngle(45.1)]).target, isNull);
      expect(find([atAngle(-45.1)]).target, isNull);
    });

    test('behind is outside', () {
      expect(find([atAngle(180)]).target, isNull);
    });

    test('it follows the direction that the player faces', () {
      final candidates = [at('a', 0, 1)];

      expect(find(candidates).target, isNull);
      expect(
        find(candidates, facing: const MapPoint(x: 0, y: 1)).target,
        isNotNull,
      );
    });

    test('the direction does not have to be a unit vector', () {
      final result = find([at('a', 1, 0)], facing: const MapPoint(x: 7, y: 0));

      expect(result.target, isNotNull);
    });
  });

  group('inside the footprint (distance 0)', () {
    const house = ActionCandidate(
      id: 'house',
      definition: object,
      footprint: Footprint.polygon(
        points: [
          MapPoint(x: 8, y: 8),
          MapPoint(x: 12, y: 8),
          MapPoint(x: 12, y: 12),
          MapPoint(x: 8, y: 12),
        ],
      ),
      depth: 0,
    );

    test('it is a target whatever way the player faces', () {
      for (final facing in const [
        MapPoint(x: 1, y: 0),
        MapPoint(x: -1, y: 0),
        MapPoint(x: 0, y: -1),
      ]) {
        expect(find(const [house], facing: facing).target?.id, 'house');
      }
    });

    test('it is a target even if the direction is not known', () {
      final result = find(const [house], facing: MapPoint.zero);

      expect(result.target?.id, 'house');
    });

    test('with no direction nothing else is in front', () {
      final result = find([at('a', 1, 0)], facing: MapPoint.zero);

      expect(result.target, isNull);
    });
  });

  group('the nearest wins', () {
    test('the nearer of two', () {
      final result = find([at('far', 1.4, 0), at('near', 1, 0)]);

      expect(result.target?.id, 'near');
    });

    test('a candidate with a footprint that is not a shape is skipped', () {
      const empty = ActionCandidate(
        id: 'empty',
        definition: object,
        footprint: Footprint.polygon(points: []),
        depth: 0,
      );

      final result = find([empty, at('a', 1, 0)]);

      expect(result.target?.id, 'a');
    });

    test('it does not depend on the order of the candidates', () {
      final a = at('a', 1, 0);
      final b = at('b', 1.3, 0);

      expect(find([a, b]).target?.id, find([b, a]).target?.id);
    });
  });

  group('a tie', () {
    test('a difference of 0,04 is a tie: the lower on the screen wins', () {
      final result = find([
        at('near', 1, 0, depth: 10),
        at('low', 1.04, 0, depth: 20),
      ]);

      expect(result.target?.id, 'low');
    });

    test('a difference of 0,06 is not a tie: the nearer wins', () {
      final result = find([
        at('near', 1, 0, depth: 10),
        at('low', 1.06, 0, depth: 20),
      ]);

      expect(result.target?.id, 'near');
    });

    test('a difference of exactly 0,05 is not a tie', () {
      final result = find([
        at('near', 1, 0, depth: 10),
        at('low', 1.05, 0, depth: 20),
      ]);

      expect(result.target?.id, 'near');
    });

    test('with the same depth too, the id decides, always the same way', () {
      final a = find([at('b', 1, 0), at('a', 1, 0)]);
      final b = find([at('a', 1, 0), at('b', 1, 0)]);

      expect(a.target?.id, 'a');
      expect(b.target?.id, 'a');
    });
  });

  group('the margin', () {
    TargetState holding(String id, {Duration since = interval}) =>
        TargetState(currentId: id, sinceChange: since);

    test('the target stays if the other is nearer by less than 0,25', () {
      final result = find([
        at('held', 1.2, 0),
        at('other', 1, 0),
      ], state: holding('held'));

      expect(result.target?.id, 'held');
    });

    test('the target stays if the other is nearer by exactly 0,25', () {
      final result = find([
        at('held', 1.25, 0),
        at('other', 1, 0),
      ], state: holding('held'));

      expect(result.target?.id, 'held');
    });

    test('the target changes if the other is nearer by more than 0,25', () {
      final result = find([
        at('held', 1.3, 0),
        at('other', 1, 0),
      ], state: holding('held'));

      expect(result.target?.id, 'other');
      expect(result.state.sinceChange, Duration.zero);
    });

    test('the target stays while it is in front, even if it is not the '
        'nearest', () {
      final result = find([
        at('held', 1.4, 0),
        at('other', 1.3, 0),
      ], state: holding('held'));

      expect(result.target?.id, 'held');
    });

    test('a target that leaves the front is replaced by the best one', () {
      final result = find([
        at('held', 0, 1),
        at('other', 1, 0),
      ], state: holding('held'));

      expect(result.target?.id, 'other');
    });
  });

  group('the interval between changes', () {
    TargetState holding(String? id, Duration since) =>
        TargetState(currentId: id, sinceChange: since);

    test('a change 149 ms after the last one waits', () {
      final result = find(
        [at('held', 1.4, 0), at('other', 1, 0)],
        state: holding('held', const Duration(milliseconds: 100)),
        elapsed: const Duration(milliseconds: 49),
      );

      expect(result.target?.id, 'held');
      expect(result.state.sinceChange, const Duration(milliseconds: 149));
    });

    test('a change 150 ms after the last one goes through', () {
      final result = find(
        [at('held', 1.4, 0), at('other', 1, 0)],
        state: holding('held', const Duration(milliseconds: 100)),
        elapsed: const Duration(milliseconds: 50),
      );

      expect(result.target?.id, 'other');
      expect(result.state.sinceChange, Duration.zero);
    });

    test('losing the target waits too, and the old one stays meanwhile', () {
      final result = find(
        [at('held', 0, 1)],
        state: holding('held', const Duration(milliseconds: 100)),
        elapsed: const Duration(milliseconds: 49),
      );

      expect(result.target?.id, 'held');
      expect(result.state.currentId, 'held');
    });

    test('losing the target goes through after 150 ms', () {
      final result = find(
        [at('held', 0, 1)],
        state: holding('held', const Duration(milliseconds: 100)),
        elapsed: const Duration(milliseconds: 50),
      );

      expect(result.target, isNull);
      expect(result.state.currentId, isNull);
      expect(result.state.sinceChange, Duration.zero);
    });

    test('finding a target after none waits too', () {
      final waiting = find(
        [at('a', 1, 0)],
        state: holding(null, const Duration(milliseconds: 100)),
        elapsed: const Duration(milliseconds: 49),
      );
      final ready = find(
        [at('a', 1, 0)],
        state: holding(null, const Duration(milliseconds: 100)),
        elapsed: const Duration(milliseconds: 50),
      );

      expect(waiting.target, isNull);
      expect(ready.target?.id, 'a');
    });

    test('with no change the time goes on adding up', () {
      final result = find(
        [at('held', 1, 0)],
        state: holding('held', const Duration(milliseconds: 30)),
        elapsed: const Duration(milliseconds: 16),
      );

      expect(result.target?.id, 'held');
      expect(result.state.sinceChange, const Duration(milliseconds: 46));
    });

    test('a target that is not in the list any more is no target, and the '
        'state does not change before the interval', () {
      final result = find(
        const [],
        state: holding('gone', const Duration(milliseconds: 10)),
        elapsed: const Duration(milliseconds: 5),
      );

      expect(result.target, isNull);
      expect(result.state.currentId, 'gone');
    });
  });

  group('other cones', () {
    test('a cone of 360 degrees takes in what is behind', () {
      const wide = ActionTargetFinder(
        ActionRules(
          reachTiles: 1.5,
          animalReachTiles: 2,
          coneDegrees: 360,
          switchMarginTiles: 0.25,
          tieTiles: 0.05,
          minSwitchMilliseconds: 150,
          footprintRadiusTiles: 0.5,
          facingMinTilt: 0.1,
          holeDp: 96,
          buttonDp: 88,
          pressMilliseconds: 80,
          blinkMilliseconds: 150,
          contourDp: 2,
          idleOpacity: 0.5,
          useAction: ActionLabel(id: 'use', textKey: 'actionUse'),
          actions: [],
        ),
      );

      final result = wide.find(
        player: player,
        facing: east,
        candidates: [at('behind', -1, 0)],
        state: fresh,
        elapsed: Duration.zero,
      );

      expect(result.target?.id, 'behind');
    });
  });
}
