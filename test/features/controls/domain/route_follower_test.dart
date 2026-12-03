import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/route_step.dart';
import 'package:querencia/features/controls/domain/services/route_follower.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

void main() {
  const follower = RouteFollower();

  Matcher near(double x, double y) => predicate<MapPoint>(
    (p) => (p.x - x).abs() < 1e-9 && (p.y - y).abs() < 1e-9,
    'is near ($x, $y)',
  );

  double distance(MapPoint a, MapPoint b) =>
      math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

  group('a route with no points', () {
    test('has arrived, wherever the object is', () {
      final step = follower.advance(
        position: const MapPoint(x: 2, y: 3),
        waypoints: const [],
        distance: 5,
      );

      expect(step.arrived, isTrue);
      expect(step.target, const MapPoint(x: 2, y: 3));
      expect(step.remaining, isEmpty);
    });
  });

  group('a step towards the first point', () {
    test('goes as far as it is asked, in a straight line', () {
      final step = follower.advance(
        position: MapPoint.zero,
        waypoints: const [MapPoint(x: 10, y: 0)],
        distance: 3,
      );

      expect(step.target, near(3, 0));
      expect(step.arrived, isFalse);
      expect(step.remaining, const [MapPoint(x: 10, y: 0)]);
    });

    test('goes in the direction of the point, also in a slant', () {
      final step = follower.advance(
        position: const MapPoint(x: 1, y: 1),
        waypoints: const [MapPoint(x: 4, y: 5)],
        distance: 2.5,
      );

      // The point is 5 away, along (0.6, 0.8).
      expect(step.target, near(1 + 0.6 * 2.5, 1 + 0.8 * 2.5));
    });

    test('that is as long as what is left reaches the point and arrives', () {
      final step = follower.advance(
        position: MapPoint.zero,
        waypoints: const [MapPoint(x: 3, y: 4)],
        distance: 5,
      );

      expect(step.target, const MapPoint(x: 3, y: 4));
      expect(step.arrived, isTrue);
      expect(step.remaining, isEmpty);
    });

    test('that is longer than what is left stops at the point, not beyond', () {
      final step = follower.advance(
        position: MapPoint.zero,
        waypoints: const [MapPoint(x: 3, y: 0)],
        distance: 100,
      );

      expect(step.target, const MapPoint(x: 3, y: 0));
      expect(step.arrived, isTrue);
    });
  });

  group('a step that goes over a point that is not the last', () {
    const waypoints = [
      MapPoint(x: 2, y: 0),
      MapPoint(x: 2, y: 5),
      MapPoint(x: 8, y: 5),
    ];

    test('stops at it, so that a corner is not cut', () {
      final step = follower.advance(
        position: MapPoint.zero,
        waypoints: waypoints,
        distance: 1000,
      );

      expect(step.target, const MapPoint(x: 2, y: 0));
      expect(step.arrived, isFalse);
      expect(step.remaining, waypoints.sublist(1));
    });

    test('goes on from it with the next step', () {
      var position = MapPoint.zero;
      var remaining = waypoints;
      final visited = <MapPoint>[];
      for (var i = 0; i < 10; i++) {
        final step = follower.advance(
          position: position,
          waypoints: remaining,
          distance: 1000,
        );
        visited.add(step.target);
        position = step.target;
        remaining = step.remaining;
        if (step.arrived) break;
      }

      expect(visited, waypoints);
    });

    test('does not skip any point whatever the time of the step', () {
      for (final stepLength in [0.1, 0.5, 1.0, 2.0, 7.0, 50.0]) {
        var position = MapPoint.zero;
        var remaining = waypoints;
        final visited = <MapPoint>[];
        var steps = 0;
        while (steps < 10000) {
          final step = follower.advance(
            position: position,
            waypoints: remaining,
            distance: stepLength,
          );
          // A point that leaves the route is always the first one, and the
          // object is at it (to the arithmetic of the steps) or ends there.
          if (remaining.length != step.remaining.length) {
            final left = remaining.first;
            expect(
              math.min(
                distance(position, left),
                distance(step.target, left),
              ),
              lessThan(1e-9),
              reason: '$stepLength: $left',
            );
            visited.add(left);
          }
          position = step.target;
          remaining = step.remaining;
          steps++;
          if (step.arrived) break;
        }

        expect(visited, waypoints, reason: '$stepLength');
      }
    });

    test('every step stays on the route, never cuts across it', () {
      var position = MapPoint.zero;
      var remaining = waypoints;
      const segments = [
        (MapPoint.zero, MapPoint(x: 2, y: 0)),
        (MapPoint(x: 2, y: 0), MapPoint(x: 2, y: 5)),
        (MapPoint(x: 2, y: 5), MapPoint(x: 8, y: 5)),
      ];
      var steps = 0;
      while (steps < 1000) {
        final step = follower.advance(
          position: position,
          waypoints: remaining,
          distance: 0.7,
        );
        final onRoute = segments.any((s) {
          final (a, b) = s;
          return (distance(a, step.target) +
                      distance(step.target, b) -
                      distance(a, b))
                  .abs() <
              1e-9;
        });
        expect(onRoute, isTrue, reason: '${step.target}');
        position = step.target;
        remaining = step.remaining;
        steps++;
        if (step.arrived) break;
      }

      expect(position, const MapPoint(x: 8, y: 5));
    });

    test('walks the whole length of the route, and not more', () {
      var position = MapPoint.zero;
      var remaining = waypoints;
      var walked = 0.0;
      while (true) {
        final step = follower.advance(
          position: position,
          waypoints: remaining,
          distance: 0.7,
        );
        walked += distance(position, step.target);
        position = step.target;
        remaining = step.remaining;
        if (step.arrived) break;
      }

      expect(walked, closeTo(2 + 5 + 6, 1e-9));
    });
  });

  group('a step of no length', () {
    test('does not move and keeps the route', () {
      final step = follower.advance(
        position: const MapPoint(x: 1, y: 1),
        waypoints: const [MapPoint(x: 4, y: 4)],
        distance: 0,
      );

      expect(step.target, const MapPoint(x: 1, y: 1));
      expect(step.arrived, isFalse);
      expect(step.remaining, const [MapPoint(x: 4, y: 4)]);
    });

    test('a negative one is the same', () {
      final step = follower.advance(
        position: const MapPoint(x: 1, y: 1),
        waypoints: const [MapPoint(x: 4, y: 4)],
        distance: -3,
      );

      expect(step.target, const MapPoint(x: 1, y: 1));
      expect(step.remaining, const [MapPoint(x: 4, y: 4)]);
    });

    test('not a number is the same', () {
      final step = follower.advance(
        position: const MapPoint(x: 1, y: 1),
        waypoints: const [MapPoint(x: 4, y: 4)],
        distance: double.nan,
      );

      expect(step.target, const MapPoint(x: 1, y: 1));
      expect(step.arrived, isFalse);
    });
  });

  group('points where the object already is', () {
    test('are left behind', () {
      final step = follower.advance(
        position: const MapPoint(x: 1, y: 1),
        waypoints: const [MapPoint(x: 1, y: 1), MapPoint(x: 5, y: 1)],
        distance: 1,
      );

      expect(step.target, near(2, 1));
      expect(step.remaining, const [MapPoint(x: 5, y: 1)]);
    });

    test('a route that only has that point has arrived', () {
      final step = follower.advance(
        position: const MapPoint(x: 1, y: 1),
        waypoints: const [MapPoint(x: 1, y: 1)],
        distance: 1,
      );

      expect(step.arrived, isTrue);
      expect(step.remaining, isEmpty);
    });

    test('zero distance does not leave them behind a point that is far', () {
      final step = follower.advance(
        position: const MapPoint(x: 1, y: 1),
        waypoints: const [MapPoint(x: 9, y: 9)],
        distance: 0,
      );

      expect(step.remaining, const [MapPoint(x: 9, y: 9)]);
    });
  });

  group('the route that it is given', () {
    test('is not changed', () {
      final waypoints = [
        const MapPoint(x: 2, y: 0),
        const MapPoint(x: 2, y: 5),
      ];

      follower.advance(
        position: MapPoint.zero,
        waypoints: waypoints,
        distance: 100,
      );

      expect(waypoints, hasLength(2));
    });
  });

  group('RouteStep', () {
    test('compare by value', () {
      const step = RouteStep(
        target: MapPoint(x: 1, y: 2),
        remaining: [MapPoint(x: 3, y: 4)],
        arrived: false,
      );

      expect(step, step.copyWith());
      expect(step, isNot(step.copyWith(arrived: true)));
    });
  });
}
