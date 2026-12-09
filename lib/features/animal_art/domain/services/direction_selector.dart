import 'dart:math' as math;

import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_rules.dart';

/// Chooses which of the eight directions an animal faces on the screen.
///
/// The heading comes from the real step of the animal, as it is seen on the
/// screen. The eight sectors are 45° wide and centred on s, sw, w, nw, n, ne,
/// e and se. To stop an animal that walks along the limit of two sectors from
/// flickering, it only leaves its sector when the heading is more than the
/// hysteresis of the rules past the limit. An animal that does not move keeps
/// the direction it had (spec 008, RF-4).
class DirectionSelector {
  /// Creates a selector with the hysteresis and the idle speed of the rules.
  const DirectionSelector(this._rules);

  final AnimalRules _rules;

  static const double _sector = 45;

  /// The direction of an animal that faced `previous` and now
  /// steps ([screenDx], [screenDy]) on the screen (x to the right, y down)
  /// at [tilesPerSecond] on the ground.
  ///
  /// With no [previous] direction (the animal has just appeared) and no
  /// movement, it looks at the camera ([AnimalFacing.s]).
  AnimalFacing pick({
    required AnimalFacing? previous,
    required double screenDx,
    required double screenDy,
    required double tilesPerSecond,
  }) {
    final stopped =
        !screenDx.isFinite ||
        !screenDy.isFinite ||
        !tilesPerSecond.isFinite ||
        tilesPerSecond < _rules.idleBelowTilesPerSecond ||
        (screenDx == 0 && screenDy == 0);
    if (stopped) return previous ?? AnimalFacing.s;

    // 0° is down the screen (s) and it grows towards the left (sw, w, ...).
    final heading = _normalized(
      math.atan2(-screenDx, screenDy) * 180 / math.pi,
    );
    if (previous != null) {
      final away = _apart(heading, previous.index * _sector);
      if (away <= _sector / 2 + _rules.directionHysteresisDegrees) {
        return previous;
      }
    }
    final index = (heading / _sector).round() % AnimalFacing.values.length;
    return AnimalFacing.values[index];
  }

  static double _normalized(double degrees) {
    final wrapped = degrees % 360;
    return wrapped < 0 ? wrapped + 360 : wrapped;
  }

  /// The angle between two headings, from 0 to 180.
  static double _apart(double a, double b) {
    final difference = (a - b).abs() % 360;
    return difference > 180 ? 360 - difference : difference;
  }
}
