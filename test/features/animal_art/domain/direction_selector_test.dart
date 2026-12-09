import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_rules.dart';
import 'package:querencia/features/animal_art/domain/services/direction_selector.dart';

const _rules = AnimalRules(
  fps: 12,
  idleBelowTilesPerSecond: 0.1,
  playbackMin: 0.8,
  playbackMax: 1.2,
  directionHysteresisDegrees: 10,
  shadowWidthRatio: 0.7,
  shadowHeightRatio: 0.35,
  shadowOpacity: 0.35,
  cullMarginTiles: 1,
  strideTolerance: 0.1,
);

/// A heading in degrees on the screen: 0 is down (s), 90 is to the left (w),
/// 180 is up (n), 270 is to the right (e). Returns the step on the screen.
({double dx, double dy}) heading(double degrees) {
  final radians = degrees * math.pi / 180;
  return (dx: -math.sin(radians), dy: math.cos(radians));
}

void main() {
  const selector = DirectionSelector(_rules);

  AnimalFacing pick(
    double degrees, {
    AnimalFacing? previous,
    double speed = 1,
  }) {
    final h = heading(degrees);
    return selector.pick(
      previous: previous,
      screenDx: h.dx,
      screenDy: h.dy,
      tilesPerSecond: speed,
    );
  }

  group('with nothing before, the animal takes the sector of its heading', () {
    final expected = <(double, AnimalFacing)>[
      (0, AnimalFacing.s),
      (45, AnimalFacing.sw),
      (90, AnimalFacing.w),
      (135, AnimalFacing.nw),
      (180, AnimalFacing.n),
      (225, AnimalFacing.ne),
      (270, AnimalFacing.e),
      (315, AnimalFacing.se),
    ];
    for (final (degrees, facing) in expected) {
      test('$degrees° looks ${facing.name}', () {
        expect(pick(degrees), facing);
        expect(pick(degrees + 20), facing);
        expect(pick(degrees - 20), facing);
      });
    }

    test('right across the limit it takes the nearest one', () {
      expect(pick(22), AnimalFacing.s);
      expect(pick(23), AnimalFacing.sw);
      expect(pick(338), AnimalFacing.s);
      expect(pick(337), AnimalFacing.se);
    });
  });

  group('the screen directions are the ones of the world', () {
    test('down the screen is s, to the right is e, up is n, left is w', () {
      expect(
        selector.pick(
          previous: null,
          screenDx: 0,
          screenDy: 1,
          tilesPerSecond: 1,
        ),
        AnimalFacing.s,
      );
      expect(
        selector.pick(
          previous: null,
          screenDx: 1,
          screenDy: 0,
          tilesPerSecond: 1,
        ),
        AnimalFacing.e,
      );
      expect(
        selector.pick(
          previous: null,
          screenDx: 0,
          screenDy: -1,
          tilesPerSecond: 1,
        ),
        AnimalFacing.n,
      );
      expect(
        selector.pick(
          previous: null,
          screenDx: -1,
          screenDy: 0,
          tilesPerSecond: 1,
        ),
        AnimalFacing.w,
      );
    });

    test('the length of the step does not matter, only where it points', () {
      expect(
        selector.pick(
          previous: null,
          screenDx: 300,
          screenDy: 300,
          tilesPerSecond: 1,
        ),
        AnimalFacing.se,
      );
    });
  });

  group('hysteresis of 10°', () {
    test('keeps the sector until the heading is 10° past its limit', () {
      // The limit of s is at 22.5°, so it changes beyond 32.5°.
      expect(pick(25, previous: AnimalFacing.s), AnimalFacing.s);
      expect(pick(32, previous: AnimalFacing.s), AnimalFacing.s);
      expect(pick(33, previous: AnimalFacing.s), AnimalFacing.sw);
    });

    test('works in both turns of a sector', () {
      expect(pick(-32, previous: AnimalFacing.s), AnimalFacing.s);
      expect(pick(-33, previous: AnimalFacing.s), AnimalFacing.se);
    });

    test('works across the 0°/360° seam', () {
      // se is centred at 315°, its far limit towards s is at 337.5° + 10°.
      expect(pick(345, previous: AnimalFacing.se), AnimalFacing.se);
      expect(pick(348, previous: AnimalFacing.se), AnimalFacing.s);
      expect(pick(10, previous: AnimalFacing.se), AnimalFacing.s);
    });

    test('a flicker around a limit does not make the animal flicker', () {
      var facing = AnimalFacing.s;
      final seen = <AnimalFacing>{};
      for (final degrees in [20, 24, 21, 26, 22, 28, 23, 27]) {
        facing = pick(degrees.toDouble(), previous: facing);
        seen.add(facing);
      }
      expect(seen, {AnimalFacing.s});
    });

    test('a turn of 180° changes at once to the opposite sector', () {
      expect(pick(180, previous: AnimalFacing.s), AnimalFacing.n);
    });

    test('a big jump goes to the nearest sector, not to the next one', () {
      expect(pick(95, previous: AnimalFacing.s), AnimalFacing.w);
      expect(pick(262, previous: AnimalFacing.s), AnimalFacing.e);
    });

    test('with no hysteresis in the rules, it changes at the limit', () {
      const bare = DirectionSelector(
        AnimalRules(
          fps: 12,
          idleBelowTilesPerSecond: 0.1,
          playbackMin: 0.8,
          playbackMax: 1.2,
          directionHysteresisDegrees: 0,
          shadowWidthRatio: 0.7,
          shadowHeightRatio: 0.35,
          shadowOpacity: 0.35,
          cullMarginTiles: 1,
          strideTolerance: 0.1,
        ),
      );
      final h = heading(23);
      expect(
        bare.pick(
          previous: AnimalFacing.s,
          screenDx: h.dx,
          screenDy: h.dy,
          tilesPerSecond: 1,
        ),
        AnimalFacing.sw,
      );
    });
  });

  group('when the animal does not move', () {
    test('it keeps the last direction, whatever the step says', () {
      expect(pick(180, previous: AnimalFacing.e, speed: 0), AnimalFacing.e);
      expect(pick(0, previous: AnimalFacing.nw, speed: 0.09), AnimalFacing.nw);
    });

    test('it moves again from the speed that is no longer idle', () {
      expect(pick(180, previous: AnimalFacing.e, speed: 0.1), AnimalFacing.n);
    });

    test('with nothing before it looks at the camera (s)', () {
      expect(pick(90, speed: 0), AnimalFacing.s);
    });

    test('a step that is not a number counts as not moving', () {
      for (final bad in [double.nan, double.infinity]) {
        expect(
          selector.pick(
            previous: AnimalFacing.w,
            screenDx: bad,
            screenDy: 1,
            tilesPerSecond: 1,
          ),
          AnimalFacing.w,
        );
      }
    });

    test(
      'a zero step counts as not moving, even if the speed says it does',
      () {
        expect(
          selector.pick(
            previous: AnimalFacing.ne,
            screenDx: 0,
            screenDy: 0,
            tilesPerSecond: 1,
          ),
          AnimalFacing.ne,
        );
      },
    );
  });
}
