import 'dart:math' as math;

import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_action.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_wander_rules.dart';
import 'package:querencia/features/world_scene/domain/services/hen_surroundings.dart';

/// Decides what one hen does, and nothing else: it rests, walks to a free
/// spot in a straight line (no search of paths) or eats.
///
/// Each time an activity ends, the next one is chosen by the weights of the
/// rules (50 % rest, 30 % walk, 20 % eat). A walk goes to a spot at no more
/// than the furthest distance of the rules, in view and free; if there is
/// none after a few tries, the hen rests. While it walks, the spot is checked
/// once every `recomputeSeconds`, and only then is it changed, so a hen never
/// recalculates more than once in that time; no walk starts within that time
/// of the last choice of spot either (spec 008, RF-17, RF-18, RF-19).
///
/// The brain does not move the hen: the game moves it towards [target] at its
/// walking speed and tells where it is at each step. It does not read any
/// clock (the time comes as a step) and its random numbers are given, so the
/// same seed gives the same hen.
class HenBrain {
  /// Creates the brain of a hen that rests first, with the rules of its
  /// wandering and the random numbers it is given.
  HenBrain(this._rules, this._random) {
    _startRest();
    _sinceChoice = _rules.recomputeSeconds;
    _sinceCheck = 0;
  }

  final HenWanderRules _rules;
  final math.Random _random;

  /// How many spots it tries before it gives up and rests.
  static const int _tries = 8;

  /// The nearest spot it walks to, so that a walk is worth seeing.
  static const double _nearestWalk = 0.5;

  /// How near to the spot the hen has to be to have got there, in tiles.
  static const double _arrival = 0.05;

  HenActivity _activity = HenActivity.rest;
  MapPoint? _target;
  double _timeLeft = 0;
  late double _sinceChoice;
  late double _sinceCheck;

  /// What the hen is doing.
  HenActivity get activity => _activity;

  /// The spot it walks to, if it walks.
  MapPoint? get target => _target;

  /// Starts again from rest, with a new time and no spot. For when the app
  /// comes back from the background: the time that went by is not counted.
  void resetTimers() {
    _startRest();
    _sinceChoice = _rules.recomputeSeconds;
    _sinceCheck = 0;
  }

  /// Advances the hen by [elapsed] and tells what it does now, with the hen
  /// at [position].
  ///
  /// A [position] that is not a number leaves everything as it is and gives a
  /// rest; a step that is not forward counts no time.
  HenAction step(
    Duration elapsed, {
    required MapPoint position,
    required HenSurroundings surroundings,
  }) {
    if (!position.x.isFinite || !position.y.isFinite) {
      return const HenAction(HenActivity.rest);
    }
    if (elapsed > Duration.zero) {
      final seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
      _sinceChoice += seconds;
      _sinceCheck += seconds;
      if (_activity != HenActivity.walk) _timeLeft -= seconds;
    }

    switch (_activity) {
      case HenActivity.rest:
      case HenActivity.eat:
        if (_timeLeft <= 0) _chooseNext(position, surroundings);
      case HenActivity.walk:
        final target = _target!;
        if (_distance(position, target) <= _arrival) {
          _chooseNext(position, surroundings);
        } else if (_sinceCheck >= _rules.recomputeSeconds) {
          _sinceCheck = 0;
          final good =
              surroundings.isFreeSpot(target) &&
              surroundings.isSegmentFree(position, target);
          if (!good) _startWalkOrRest(position, surroundings);
        }
    }
    return HenAction(_activity, target: _target);
  }

  void _chooseNext(MapPoint position, HenSurroundings surroundings) {
    final total = _rules.restWeight + _rules.walkWeight + _rules.eatWeight;
    final draw = _random.nextDouble() * total;
    if (draw < _rules.restWeight) {
      _startRest();
    } else if (draw < _rules.restWeight + _rules.walkWeight) {
      if (_sinceChoice >= _rules.recomputeSeconds) {
        _startWalkOrRest(position, surroundings);
      } else {
        _startRest();
      }
    } else {
      _startEat();
    }
  }

  void _startRest() {
    _activity = HenActivity.rest;
    _target = null;
    _timeLeft = _between(_rules.restMinSeconds, _rules.restMaxSeconds);
  }

  void _startEat() {
    _activity = HenActivity.eat;
    _target = null;
    _timeLeft = _between(_rules.eatMinSeconds, _rules.eatMaxSeconds);
  }

  void _startWalkOrRest(MapPoint from, HenSurroundings surroundings) {
    _sinceChoice = 0;
    _sinceCheck = 0;
    final nearest = math.min(_nearestWalk, _rules.walkMaxTiles);
    for (var i = 0; i < _tries; i++) {
      final angle = _random.nextDouble() * 2 * math.pi;
      final far =
          nearest + _random.nextDouble() * (_rules.walkMaxTiles - nearest);
      final spot = MapPoint(
        x: from.x + math.cos(angle) * far,
        y: from.y + math.sin(angle) * far,
      );
      if (surroundings.isFreeSpot(spot) &&
          surroundings.isSegmentFree(from, spot)) {
        _activity = HenActivity.walk;
        _target = spot;
        _timeLeft = 0;
        return;
      }
    }
    _startRest();
  }

  double _between(double least, double most) =>
      least + _random.nextDouble() * (most - least);

  static double _distance(MapPoint a, MapPoint b) {
    final dx = a.x - b.x;
    final dy = a.y - b.y;
    return math.sqrt(dx * dx + dy * dy);
  }
}
