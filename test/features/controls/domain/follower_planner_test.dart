import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/follower_plan.dart';
import 'package:querencia/features/controls/domain/services/follower_planner.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

void main() {
  const rules = ControlsRules(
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

  NavigationGrid gridOf([List<CollisionShape> zones = const []]) =>
      NavigationGrid(
        bounds: const MapBounds(x0: 0, y0: 0, x1: 20, y1: 12),
        cellSize: 0.5,
        radius: 0.25,
        shapes: zones,
      );

  double distance(MapPoint a, MapPoint b) =>
      math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

  late FollowerPlanner planner;
  late NavigationGrid grid;

  setUp(() {
    planner = FollowerPlanner(rules);
    grid = gridOf();
  });

  FollowerPlan planFor(MapPoint dog, MapPoint player, [NavigationGrid? on]) =>
      planner.plan(dog: dog, player: player, grid: on ?? grid);

  MapPoint goalOf(FollowerPlan plan) => (plan as FollowerGoTo).goal;

  const player = MapPoint(x: 10, y: 6);

  group('between 2 and 3 tiles', () {
    test('the dog stays where it is', () {
      for (final d in [2.0, 2.2, 2.5, 2.9, 3.0]) {
        final plan = planFor(MapPoint(x: 10 + d, y: 6), player);

        expect(plan, const FollowerPlan.stay(), reason: '$d');
      }
    });

    test('in any direction', () {
      for (var degrees = 0; degrees < 360; degrees += 30) {
        final angle = degrees * math.pi / 180;
        final dog = MapPoint(
          x: player.x + math.cos(angle) * 2.5,
          y: player.y + math.sin(angle) * 2.5,
        );

        expect(
          planFor(dog, player),
          const FollowerPlan.stay(),
          reason: '$degrees',
        );
      }
    });

    test('and it goes on staying as the player stays', () {
      for (var i = 0; i < 20; i++) {
        expect(
          planFor(const MapPoint(x: 12.5, y: 6), player),
          const FollowerPlan.stay(),
        );
      }
    });
  });

  group('further than 3 tiles', () {
    test('the dog goes to a point 2.5 tiles from the player, on its side', () {
      final plan = planFor(const MapPoint(x: 16, y: 6), player);

      expect(plan, isA<FollowerGoTo>());
      final goal = goalOf(plan);
      expect(goal.x, closeTo(12.5, 1e-9));
      expect(goal.y, closeTo(6, 1e-9));
    });

    test('in a slant the goal is on the line between the two', () {
      // The dog is 5 tiles away along (0.8, 0.6).
      final plan = planFor(const MapPoint(x: 14, y: 9), player);

      final goal = goalOf(plan);
      expect(goal.x, closeTo(10 + 0.8 * 2.5, 1e-9));
      expect(goal.y, closeTo(6 + 0.6 * 2.5, 1e-9));
      expect(distance(goal, player), closeTo(2.5, 1e-9));
    });

    test('a little over 3 is already further', () {
      expect(
        planFor(const MapPoint(x: 13.01, y: 6), player),
        isA<FollowerGoTo>(),
      );
    });

    test('goes on until it is at 2.5, and then stays', () {
      expect(
        planFor(const MapPoint(x: 13.2, y: 6), player),
        isA<FollowerGoTo>(),
      );

      // It has walked in, but is still not at the middle of the band.
      expect(
        planFor(const MapPoint(x: 12.9, y: 6), player),
        isA<FollowerGoTo>(),
      );
      expect(
        planFor(const MapPoint(x: 12.6, y: 6), player),
        isA<FollowerGoTo>(),
      );

      // Now it is.
      expect(
        planFor(const MapPoint(x: 12.5, y: 6), player),
        const FollowerPlan.stay(),
      );
    });

    test('after arriving it does not start again at 2.9', () {
      planFor(const MapPoint(x: 13.2, y: 6), player);
      planFor(const MapPoint(x: 12.5, y: 6), player);

      expect(
        planFor(const MapPoint(x: 12.9, y: 6), player),
        const FollowerPlan.stay(),
      );
    });

    test('follows the player when it moves while the dog goes', () {
      planFor(const MapPoint(x: 16, y: 6), player);

      final plan = planFor(
        const MapPoint(x: 15, y: 6),
        const MapPoint(x: 10, y: 8),
      );

      final goal = goalOf(plan);
      expect(distance(goal, const MapPoint(x: 10, y: 8)), closeTo(2.5, 1e-9));
    });
  });

  group('nearer than 2 tiles', () {
    test('the dog goes away to 2.5 tiles, along the line from the player', () {
      final plan = planFor(const MapPoint(x: 11, y: 6), player);

      final goal = goalOf(plan);
      expect(goal.x, closeTo(12.5, 1e-9));
      expect(goal.y, closeTo(6, 1e-9));
    });

    test('a little under 2 is already too near', () {
      expect(
        planFor(const MapPoint(x: 11.99, y: 6), player),
        isA<FollowerGoTo>(),
      );
    });

    test('goes on until it is at 2.5, and then stays', () {
      planFor(const MapPoint(x: 11, y: 6), player);

      expect(
        planFor(const MapPoint(x: 11.5, y: 6), player),
        isA<FollowerGoTo>(),
      );
      expect(
        planFor(const MapPoint(x: 12.3, y: 6), player),
        isA<FollowerGoTo>(),
      );
      expect(
        planFor(const MapPoint(x: 12.5, y: 6), player),
        const FollowerPlan.stay(),
      );
      expect(
        planFor(const MapPoint(x: 12.1, y: 6), player),
        const FollowerPlan.stay(),
      );
    });

    test('a dog on top of the player goes away in some direction', () {
      final plan = planFor(player, player);

      expect(plan, isA<FollowerGoTo>());
      expect(distance(goalOf(plan), player), closeTo(2.5, 1e-9));
    });

    test('the direction of a dog on top of the player is always the same', () {
      final first = goalOf(planFor(player, player));
      planner.reset();
      final second = goalOf(planFor(player, player));

      expect(first, second);
    });
  });

  group('with no free place at 2.5 tiles', () {
    test('goes to the free point that is nearest to it', () {
      // A wall where the goal would be: from x = 12 to 13.
      final walled = gridOf([rectangle(12, 3, 13, 9)]);

      final plan = planFor(const MapPoint(x: 16, y: 6), player, walled);

      final goal = goalOf(plan);
      expect(walled.isPointFree(goal), isTrue);
      // The goal at (12.5, 6) is in the wall: the nearest free point is beside
      // it, at 0.25 of one of its faces.
      expect(distance(goal, const MapPoint(x: 12.5, y: 6)), lessThan(0.8));
    });

    test('a goal outside the limits is brought inside', () {
      // The player is at the right limit and the dog is on top of it.
      final plan = planFor(
        const MapPoint(x: 19.7, y: 6),
        const MapPoint(x: 19.7, y: 6),
      );

      expect(plan, isA<FollowerGoTo>());
      expect(grid.isPointFree(goalOf(plan)), isTrue);
    });

    test('already at the only place there is, it stays', () {
      // The player is at the limit: the goal outside is brought to 19.75, and
      // the dog is already there.
      final plan = planFor(
        const MapPoint(x: 19.75, y: 6),
        const MapPoint(x: 19.7, y: 6),
      );

      expect(plan, const FollowerPlan.stay());
    });

    test('and stays in the same way when it comes back', () {
      planFor(const MapPoint(x: 19.75, y: 6), const MapPoint(x: 19.7, y: 6));

      expect(
        planFor(const MapPoint(x: 19.75, y: 6), const MapPoint(x: 19.7, y: 6)),
        const FollowerPlan.stay(),
      );
    });
  });

  group('the goal', () {
    test('is always a place where the dog fits, whatever the positions', () {
      final zones = [
        rectangle(4, 2, 6, 9),
        rectangle(9, 4, 12, 5),
        rectangle(14, 0, 15, 7),
      ];
      final walled = gridOf(zones);
      final random = math.Random(3);

      var goals = 0;
      for (var i = 0; i < 300; i++) {
        planner.reset();
        final dog = MapPoint(
          x: 0.25 + random.nextDouble() * 19.5,
          y: 0.25 + random.nextDouble() * 11.5,
        );
        final player = MapPoint(
          x: 0.25 + random.nextDouble() * 19.5,
          y: 0.25 + random.nextDouble() * 11.5,
        );
        if (!walled.isPointFree(dog) || !walled.isPointFree(player)) continue;

        final plan = planFor(dog, player, walled);

        if (plan is FollowerGoTo) {
          expect(walled.isPointFree(plan.goal), isTrue, reason: '$dog $player');
          goals++;
        } else {
          final d = distance(dog, player);
          expect(
            d,
            inInclusiveRange(2 - 1e-9, 3 + 1e-9),
            reason: '$dog $player',
          );
        }
      }
      expect(goals, greaterThan(50));
    });

    test('is the same for the same positions', () {
      final a = planFor(const MapPoint(x: 16, y: 6), player);
      planner.reset();
      final b = planFor(const MapPoint(x: 16, y: 6), player);

      expect(a, b);
    });
  });

  group('the distances of the rules', () {
    test('give the band and its middle', () {
      final wide = FollowerPlanner(
        rules.copyWith(dogMinTiles: 1, dogMaxTiles: 5),
      );

      expect(
        wide.plan(dog: const MapPoint(x: 14, y: 6), player: player, grid: grid),
        const FollowerPlan.stay(),
      );
      final far = wide.plan(
        dog: const MapPoint(x: 16.5, y: 6),
        player: player,
        grid: grid,
      );
      expect(distance(goalOf(far), player), closeTo(3, 1e-9));
    });
  });

  group('FollowerPlan', () {
    test('compare by value', () {
      expect(
        const FollowerPlan.goTo(MapPoint(x: 1, y: 2)),
        const FollowerPlan.goTo(MapPoint(x: 1, y: 2)),
      );
      expect(
        const FollowerPlan.goTo(MapPoint(x: 1, y: 2)),
        isNot(const FollowerPlan.goTo(MapPoint(x: 2, y: 1))),
      );
      expect(
        const FollowerPlan.stay(),
        isNot(const FollowerPlan.goTo(MapPoint.zero)),
      );
    });
  });
}
