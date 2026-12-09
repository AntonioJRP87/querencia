import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_action.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_wander_rules.dart';
import 'package:querencia/features/world_scene/domain/services/hen_brain.dart';
import 'package:querencia/features/world_scene/domain/services/hen_surroundings.dart';

const _rules = HenWanderRules(
  restMinSeconds: 2,
  restMaxSeconds: 6,
  walkMaxTiles: 3,
  eatMinSeconds: 1,
  eatMaxSeconds: 3,
  restWeight: 50,
  walkWeight: 30,
  eatWeight: 20,
  recomputeSeconds: 2,
  separationTiles: 0.5,
);

/// A random that gives the numbers it is told, in order, and then 0.5.
class _Scripted implements math.Random {
  _Scripted(this._values);

  final List<double> _values;
  int taken = 0;

  @override
  double nextDouble() {
    taken++;
    return _values.isEmpty ? 0.5 : _values.removeAt(0);
  }

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  int nextInt(int max) => throw UnimplementedError();
}

class _Surroundings implements HenSurroundings {
  _Surroundings({this.freeSpot = _yes, this.freeSegment = _yes});

  bool Function(MapPoint) freeSpot;
  bool Function(MapPoint, MapPoint) freeSegment;
  final spotsAsked = <MapPoint>[];

  static bool _yes(Object? a, [Object? b]) => true;

  @override
  bool isFreeSpot(MapPoint point) {
    spotsAsked.add(point);
    return freeSpot(point);
  }

  @override
  bool isSegmentFree(MapPoint from, MapPoint to) => freeSegment(from, to);
}

const _origin = MapPoint(x: 10, y: 10);

Duration s(double seconds) => Duration(microseconds: (seconds * 1e6).round());

double distance(MapPoint a, MapPoint b) =>
    math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));

void main() {
  group('it starts resting', () {
    test('for a time between the least and the most of the rest', () {
      // 0.5 of 2..6 s is 4 s; then 0.1 of the weights is rest again.
      final brain = HenBrain(_rules, _Scripted([0.5, 0.1]));
      final surroundings = _Surroundings();

      expect(brain.activity, HenActivity.rest);
      expect(
        brain
            .step(s(3.9), position: _origin, surroundings: surroundings)
            .activity,
        HenActivity.rest,
      );
      // Rest over: the next choice is made.
      brain.step(s(0.2), position: _origin, surroundings: surroundings);
      expect(brain.activity, HenActivity.rest);
    });

    test('and does not move while it rests', () {
      final brain = HenBrain(_rules, _Scripted([0]));
      final action = brain.step(
        s(1),
        position: _origin,
        surroundings: _Surroundings(),
      );
      expect(action.activity, HenActivity.rest);
      expect(action.target, isNull);
    });
  });

  group('what it does next is chosen by the weights 50 / 30 / 20', () {
    // The first number is the rest at the start (2 s with 0), the second
    // chooses the next activity.
    HenBrain after(List<double> script) =>
        HenBrain(_rules, _Scripted([0, ...script]));

    test('below 0.5 it rests again', () {
      final brain = after([0.49, 0.5])
        ..step(s(2), position: _origin, surroundings: _Surroundings());
      expect(brain.activity, HenActivity.rest);
    });

    test('from 0.5 to 0.8 it walks', () {
      final brain = after([0.5, 0.25, 0.5]);
      final action = brain.step(
        s(2),
        position: _origin,
        surroundings: _Surroundings(),
      );
      expect(action.activity, HenActivity.walk);
      expect(action.target, isNotNull);
      expect(
        HenBrain(_rules, _Scripted([0, 0.79, 0.25, 0.5]))
            .step(
              s(2),
              position: _origin,
              surroundings: _Surroundings(),
            )
            .activity,
        HenActivity.walk,
      );
    });

    test('from 0.8 it eats', () {
      final brain = after([0.8, 0.5]);
      final action = brain.step(
        s(2),
        position: _origin,
        surroundings: _Surroundings(),
      );
      expect(action.activity, HenActivity.eat);
      expect(action.target, isNull);
    });

    test('over many choices the shares are close to 50, 30 and 20 %', () {
      final brain = HenBrain(_rules, math.Random(7));
      final surroundings = _Surroundings();
      final counts = {for (final a in HenActivity.values) a: 0};
      var position = _origin;
      const choices = 20000;
      for (var i = 0; i < choices; i++) {
        // A step of 10 s ends any rest or meal, and the hen has got to
        // where it was going.
        final target = brain.target;
        if (target != null) position = target;
        final action = brain.step(
          s(10),
          position: position,
          surroundings: surroundings,
        );
        counts[action.activity] = counts[action.activity]! + 1;
      }
      expect(counts[HenActivity.rest]! / choices, closeTo(0.5, 0.02));
      expect(counts[HenActivity.walk]! / choices, closeTo(0.3, 0.02));
      expect(counts[HenActivity.eat]! / choices, closeTo(0.2, 0.02));
    });

    test('an activity whose weight is 0 is never chosen', () {
      const onlyEat = HenWanderRules(
        restMinSeconds: 2,
        restMaxSeconds: 6,
        walkMaxTiles: 3,
        eatMinSeconds: 1,
        eatMaxSeconds: 3,
        restWeight: 0,
        walkWeight: 0,
        eatWeight: 1,
        recomputeSeconds: 2,
        separationTiles: 0.5,
      );
      final brain = HenBrain(onlyEat, math.Random(3));
      for (var i = 0; i < 200; i++) {
        brain.step(s(10), position: _origin, surroundings: _Surroundings());
        if (i > 0) expect(brain.activity, HenActivity.eat);
      }
    });
  });

  group('a meal', () {
    test('lasts between 1 and 3 s', () {
      for (final (draw, seconds) in [(0.0, 1.0), (0.5, 2.0), (0.999, 3.0)]) {
        final brain = HenBrain(_rules, _Scripted([0, 0.9, draw, 0.1, 0.1]));
        final surroundings = _Surroundings();
        brain.step(s(2), position: _origin, surroundings: surroundings);
        expect(brain.activity, HenActivity.eat);
        brain.step(
          s(seconds - 0.05),
          position: _origin,
          surroundings: surroundings,
        );
        expect(brain.activity, HenActivity.eat, reason: 'draw $draw');
        brain.step(s(0.1), position: _origin, surroundings: surroundings);
        expect(brain.activity, isNot(HenActivity.eat), reason: 'draw $draw');
      }
    });
  });

  group('a walk', () {
    HenBrain walking(math.Random random) => HenBrain(_rules, random);

    test('goes in a straight line to a free spot at 3 tiles or less', () {
      final brain = walking(math.Random(11));
      final surroundings = _Surroundings();
      var walks = 0;
      var position = _origin;
      for (var i = 0; i < 3000; i++) {
        final action = brain.step(
          s(10),
          position: position,
          surroundings: surroundings,
        );
        final target = action.target;
        if (action.activity == HenActivity.walk) {
          walks++;
          expect(distance(position, target!), lessThanOrEqualTo(3.0 + 1e-9));
          expect(distance(position, target), greaterThan(0));
          position = target;
        }
      }
      expect(walks, greaterThan(500));
    });

    test('only goes to spots that are free and in a free straight line', () {
      final brain = walking(math.Random(5));
      // Only the spots with x above the start are free, and no line crosses
      // the column x = 11.
      final surroundings = _Surroundings(
        freeSpot: (p) => p.x > _origin.x,
        freeSegment: (a, b) => !(a.x < 11 && b.x > 11),
      );
      var walks = 0;
      for (var i = 0; i < 3000; i++) {
        final action = brain.step(
          s(10),
          position: _origin,
          surroundings: surroundings,
        );
        if (action.activity == HenActivity.walk) {
          walks++;
          expect(
            action.target!.x,
            allOf(greaterThan(_origin.x), lessThanOrEqualTo(11)),
          );
        }
      }
      expect(walks, greaterThan(0));
    });

    test('rests instead if it finds no spot to go to', () {
      final brain = walking(math.Random(5));
      final surroundings = _Surroundings(freeSpot: (_) => false);
      for (var i = 0; i < 300; i++) {
        final action = brain.step(
          s(10),
          position: _origin,
          surroundings: surroundings,
        );
        expect(action.activity, isNot(HenActivity.walk));
      }
    });

    test('tries a few spots before it gives up', () {
      // The weights say walk. The first 3 spots are not free, the 4th is.
      final surroundings = _Surroundings();
      var asked = 0;
      surroundings.freeSpot = (_) => ++asked == 4;
      final brain = HenBrain(_rules, _Scripted([0, 0.6]));
      final action = brain.step(
        s(2),
        position: _origin,
        surroundings: surroundings,
      );

      expect(action.activity, HenActivity.walk);
      expect(surroundings.spotsAsked, hasLength(4));
    });

    test('is over when the hen gets to the spot, and it chooses again', () {
      final brain = HenBrain(_rules, _Scripted([0, 0.6, 0.0, 0.5, 0.9]));
      final surroundings = _Surroundings();
      final walk = brain.step(
        s(2),
        position: _origin,
        surroundings: surroundings,
      );
      expect(walk.activity, HenActivity.walk);

      final still = brain.step(
        s(0.5),
        position: _origin,
        surroundings: surroundings,
      );
      expect(still.target, walk.target);

      final next = brain.step(
        s(0.5),
        position: walk.target!,
        surroundings: surroundings,
      );
      expect(next.activity, isNot(HenActivity.walk));
    });

    test('keeps going to the same spot while it is still good', () {
      final brain = HenBrain(_rules, _Scripted([0, 0.6]));
      final surroundings = _Surroundings();
      final first = brain.step(
        s(2),
        position: _origin,
        surroundings: surroundings,
      );
      for (var i = 0; i < 20; i++) {
        final again = brain.step(
          s(0.25),
          position: _origin,
          surroundings: surroundings,
        );
        expect(again.target, first.target);
      }
    });
  });

  group('the destination is checked at most once every 2 s', () {
    test('a spot that stops being good is changed only after 2 s', () {
      final brain = HenBrain(_rules, _Scripted([0, 0.6, 0.25, 0.5, 0.75, 0.5]));
      final surroundings = _Surroundings();
      final first = brain.step(
        s(2),
        position: _origin,
        surroundings: surroundings,
      );
      expect(first.activity, HenActivity.walk);

      // Somebody steps onto the spot.
      surroundings.freeSpot = (p) => p != first.target;
      final asksBefore = surroundings.spotsAsked.length;
      final soon = brain.step(
        s(1.5),
        position: _origin,
        surroundings: surroundings,
      );
      expect(soon.target, first.target, reason: 'no recalculation before 2 s');
      expect(surroundings.spotsAsked, hasLength(asksBefore));

      final later = brain.step(
        s(0.6),
        position: _origin,
        surroundings: surroundings,
      );
      expect(later.target, isNot(first.target));
    });

    test('a new walk is not started within 2 s of the last choice of spot', () {
      // Walk chosen, the hen arrives after 0.5 s and the weights say walk.
      final brain = HenBrain(
        _rules,
        _Scripted([0, 0.6, 0, 0.5, 0.6, 0.1, 0.1]),
      );
      final surroundings = _Surroundings();
      final first = brain.step(
        s(2),
        position: _origin,
        surroundings: surroundings,
      );
      final second = brain.step(
        s(0.5),
        position: first.target!,
        surroundings: surroundings,
      );

      expect(second.activity, HenActivity.rest);
    });
  });

  group('after the app was in the background', () {
    test('resetTimers goes back to rest, with a new time and no spot', () {
      final brain = HenBrain(_rules, _Scripted([0, 0.6, 0.5]));
      final surroundings = _Surroundings();
      final walk = brain.step(
        s(2),
        position: _origin,
        surroundings: surroundings,
      );
      expect(walk.activity, HenActivity.walk);

      brain.resetTimers();
      expect(brain.activity, HenActivity.rest);
      expect(brain.target, isNull);
      // 0.5 of 2..6 is 4 s of rest.
      expect(
        brain
            .step(s(3.9), position: _origin, surroundings: surroundings)
            .activity,
        HenActivity.rest,
      );
    });

    test('a long pause is not paid in a rush afterwards', () {
      final brain = HenBrain(_rules, _Scripted([0.5]));
      final surroundings = _Surroundings();
      brain.resetTimers();
      // The time that went by in the background was never given to it.
      final action = brain.step(
        s(0.1),
        position: _origin,
        surroundings: surroundings,
      );
      expect(action.activity, HenActivity.rest);
    });
  });

  group('what is not valid', () {
    test('a step that goes back in time changes nothing', () {
      final brain = HenBrain(_rules, _Scripted([0, 0.6]));
      final surroundings = _Surroundings();
      brain.step(s(2), position: _origin, surroundings: surroundings);
      final target = brain.target;
      final action = brain.step(
        s(-5),
        position: _origin,
        surroundings: surroundings,
      );
      expect(action.target, target);
      expect(action.activity, HenActivity.walk);
    });

    test('a position that is not a number is a rest', () {
      final brain = HenBrain(_rules, _Scripted([0, 0.6]));
      final action = brain.step(
        s(2),
        position: const MapPoint(x: double.nan, y: 0),
        surroundings: _Surroundings(),
      );
      expect(action.activity, HenActivity.rest);
    });
  });
}
