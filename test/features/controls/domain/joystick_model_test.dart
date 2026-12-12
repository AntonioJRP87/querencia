import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/services/joystick_model.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';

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
  const model = JoystickModel(rules);

  /// A canvas of 800 × 360 dp with the safe zone of the GDD (section 19.0):
  /// 32 dp on the left and right, 8 dp above and below.
  const safe = ScreenRect(left: 32, top: 8, right: 768, bottom: 352);

  ScreenPoint at(double x, double y) => ScreenPoint(x: x, y: y);

  Matcher near(ScreenPoint p, [double tolerance = 1e-9]) =>
      predicate<ScreenPoint>(
        (v) => (v.x - p.x).abs() < tolerance && (v.y - p.y).abs() < tolerance,
        'is near (${p.x}, ${p.y})',
      );

  group('the side by default', () {
    test('is the left one', () {
      expect(JoystickModel.defaultSide, JoystickSide.left);
    });

    test('has two sides', () {
      expect(JoystickSide.values, [JoystickSide.left, JoystickSide.right]);
    });
  });

  group('the sizes of the joystick', () {
    test('are the ones of the rules', () {
      expect(model.baseDiameter, 112);
      expect(model.thumbDiameter, 48);
    });

    test('follow the rules', () {
      final bigger = JoystickModel(
        rules.copyWith(joystickBaseDp: 140, joystickThumbDp: 60),
      );

      expect(bigger.baseDiameter, 140);
      expect(bigger.thumbDiameter, 60);
    });
  });

  group('the travel of the thumb', () {
    test('is what is left of the base once the thumb is inside', () {
      // The base is 112 dp and the thumb 48: the thumb goes 32 dp from the
      // centre and touches the edge of the base.
      expect(model.travel, 32);
    });

    test('follows the sizes of the rules', () {
      final smaller = JoystickModel(rules.copyWith(joystickBaseDp: 80));

      expect(smaller.travel, 16);
    });
  });

  group('reading the finger', () {
    test('a finger on the origin is no tilt and no direction', () {
      final reading = model.read(at(0, 0));

      expect(reading.tilt, 0);
      expect(reading.direction, at(0, 0));
      expect(reading.thumbOffset, at(0, 0));
    });

    test('half of the travel is 50 % of tilt', () {
      final reading = model.read(at(16, 0));

      expect(reading.tilt, 0.5);
      expect(reading.direction, at(1, 0));
      expect(reading.thumbOffset, at(16, 0));
    });

    test('49 % and 50 % and 100 % of tilt', () {
      expect(model.read(at(0, 15.68)).tilt, closeTo(0.49, 1e-12));
      expect(model.read(at(0, 16)).tilt, 0.5);
      expect(model.read(at(0, 32)).tilt, 1);
    });

    test('more than the travel is 100 % and the thumb stays at the edge', () {
      final reading = model.read(at(64, 0));

      expect(reading.tilt, 1);
      expect(reading.thumbOffset, at(32, 0));
      expect(reading.direction, at(1, 0));
    });

    test('goes in every direction, not only in eight', () {
      final reading = model.read(at(10, 3));

      final length = math.sqrt(10 * 10 + 3 * 3);
      expect(reading.direction, near(at(10 / length, 3 / length)));
    });

    test('has a direction of length 1 whatever the tilt', () {
      for (var degrees = 0; degrees < 360; degrees += 7) {
        final angle = degrees * math.pi / 180;
        for (final distance in [1.0, 12.0, 32.0, 90.0]) {
          final reading = model.read(
            at(math.cos(angle) * distance, math.sin(angle) * distance),
          );

          final length = math.sqrt(
            reading.direction.x * reading.direction.x +
                reading.direction.y * reading.direction.y,
          );
          expect(length, closeTo(1, 1e-9), reason: '$degrees° $distance');
        }
      }
    });

    test('keeps the direction of the finger when the thumb is stopped', () {
      final reading = model.read(at(0, -100));

      expect(reading.thumbOffset, at(0, -32));
      expect(reading.direction, at(0, -1));
    });

    test('never lets the thumb out of the base', () {
      for (var degrees = 0; degrees < 360; degrees += 5) {
        final angle = degrees * math.pi / 180;
        for (final distance in [0.5, 20.0, 31.9, 32.0, 33.0, 400.0]) {
          final reading = model.read(
            at(math.cos(angle) * distance, math.sin(angle) * distance),
          );

          final centreToThumb = math.sqrt(
            reading.thumbOffset.x * reading.thumbOffset.x +
                reading.thumbOffset.y * reading.thumbOffset.y,
          );
          // The edge of the thumb is at most at the edge of the base.
          expect(
            centreToThumb + rules.joystickThumbDp / 2,
            lessThanOrEqualTo(rules.joystickBaseDp / 2 + 1e-9),
            reason: '$degrees° $distance',
          );
          expect(reading.tilt, inInclusiveRange(0, 1));
        }
      }
    });

    test('the tilt grows with the distance', () {
      var last = -1.0;
      for (var d = 0.0; d <= 40; d += 2) {
        final tilt = model.read(at(d * 0.6, d * 0.8)).tilt;

        expect(tilt, greaterThanOrEqualTo(last));
        last = tilt;
      }
    });

    test('compare by value', () {
      expect(model.read(at(10, 5)), model.read(at(10, 5)));
      expect(model.read(at(10, 5)), isNot(model.read(at(5, 10))));
    });
  });

  group('the opacity', () {
    test('at rest is the one of the rules', () {
      expect(model.opacity(shown: false), 0.4);
    });

    test('while it is used is full', () {
      expect(model.opacity(shown: true), 1);
    });

    test('follows the rules', () {
      final fainter = JoystickModel(rules.copyWith(joystickRestOpacity: 0.25));

      expect(fainter.opacity(shown: false), 0.25);
    });
  });

  group('the zone where it appears', () {
    const width = 800.0;
    const height = 360.0;

    bool inZone(double x, double y, JoystickSide side) => model.isInZone(
      at(x, y),
      side,
      canvasWidth: width,
      canvasHeight: height,
    );

    test('on the left is the lower half of the left half', () {
      expect(inZone(100, 300, JoystickSide.left), isTrue);
      expect(inZone(399.9, 180, JoystickSide.left), isTrue);
      expect(inZone(0, 360, JoystickSide.left), isTrue);
      expect(inZone(400, 300, JoystickSide.left), isFalse);
      expect(inZone(100, 179.9, JoystickSide.left), isFalse);
      expect(inZone(600, 300, JoystickSide.left), isFalse);
    });

    test('on the right is the lower half of the right half', () {
      expect(inZone(700, 300, JoystickSide.right), isTrue);
      expect(inZone(400, 180, JoystickSide.right), isTrue);
      expect(inZone(800, 360, JoystickSide.right), isTrue);
      expect(inZone(399.9, 300, JoystickSide.right), isFalse);
      expect(inZone(700, 179.9, JoystickSide.right), isFalse);
      expect(inZone(100, 300, JoystickSide.right), isFalse);
    });

    test('is the same in a wider canvas', () {
      expect(
        model.isInZone(
          at(419, 200),
          JoystickSide.left,
          canvasWidth: 840,
          canvasHeight: 360,
        ),
        isTrue,
      );
      expect(
        model.isInZone(
          at(421, 200),
          JoystickSide.left,
          canvasWidth: 840,
          canvasHeight: 360,
        ),
        isFalse,
      );
    });
  });

  group('the origin of the joystick', () {
    test('is the touch itself when the whole base fits', () {
      expect(model.originFor(at(400, 200), safe), at(400, 200));
    });

    test('is moved so that the whole base is inside the safe zone', () {
      // The base is 112 dp: its centre has to be 56 dp from every side.
      expect(model.originFor(at(10, 350), safe), at(88, 296));
      expect(model.originFor(at(790, 10), safe), at(712, 64));
      expect(model.originFor(at(40, 300), safe), at(88, 296));
    });

    test('in each axis by its own', () {
      expect(model.originFor(at(300, 350), safe), at(300, 296));
      expect(model.originFor(at(10, 200), safe), at(88, 200));
    });

    test('is the middle of a safe zone that is smaller than the base', () {
      const narrow = ScreenRect(left: 100, top: 0, right: 180, bottom: 400);

      expect(model.originFor(at(0, 200), narrow), at(140, 200));
    });
  });

  group('where it rests', () {
    test('on the left is the corner of 128 dp of the safe zone', () {
      expect(
        model.restZone(JoystickSide.left, safe),
        const ScreenRect(left: 32, top: 224, right: 160, bottom: 352),
      );
      expect(model.restCenter(JoystickSide.left, safe), at(96, 288));
    });

    test('on the right is the other corner', () {
      expect(
        model.restZone(JoystickSide.right, safe),
        const ScreenRect(left: 640, top: 224, right: 768, bottom: 352),
      );
      expect(model.restCenter(JoystickSide.right, safe), at(704, 288));
    });

    test('has its base inside the safe zone', () {
      for (final side in JoystickSide.values) {
        final centre = model.restCenter(side, safe);
        final half = rules.joystickBaseDp / 2;

        expect(centre.x - half, greaterThanOrEqualTo(safe.left));
        expect(centre.x + half, lessThanOrEqualTo(safe.right));
        expect(centre.y - half, greaterThanOrEqualTo(safe.top));
        expect(centre.y + half, lessThanOrEqualTo(safe.bottom));
      }
    });

    test('is inside the zone where the joystick appears', () {
      for (final side in JoystickSide.values) {
        final zone = model.restZone(side, safe);

        for (final corner in [
          at(zone.left, zone.top),
          at(zone.right - 0.001, zone.top),
          at(zone.left, zone.bottom),
          at(zone.right - 0.001, zone.bottom),
        ]) {
          expect(
            model.isInZone(corner, side, canvasWidth: 800, canvasHeight: 360),
            isTrue,
            reason: '$side $corner',
          );
        }
      }
    });

    test('follows the size of the rest zone of the rules', () {
      final bigger = JoystickModel(rules.copyWith(restZoneDp: 160));

      expect(
        bigger.restZone(JoystickSide.left, safe),
        const ScreenRect(left: 32, top: 192, right: 192, bottom: 352),
      );
    });
  });

  group('the hole kept for the action button', () {
    test('with the joystick on the left is the corner on the right', () {
      expect(
        model.actionHole(JoystickSide.left, safe),
        const ScreenRect(left: 640, top: 224, right: 768, bottom: 352),
      );
    });

    test('with the joystick on the right is the corner on the left', () {
      expect(
        model.actionHole(JoystickSide.right, safe),
        const ScreenRect(left: 32, top: 224, right: 160, bottom: 352),
      );
    });

    test('is never where the joystick rests', () {
      for (final side in JoystickSide.values) {
        final rest = model.restZone(side, safe);
        final hole = model.actionHole(side, safe);

        final overlaps =
            rest.left < hole.right &&
            hole.left < rest.right &&
            rest.top < hole.bottom &&
            hole.top < rest.bottom;
        expect(overlaps, isFalse, reason: '$side');
      }
    });

    test('is big enough for the 96 dp of the action button', () {
      for (final side in JoystickSide.values) {
        final hole = model.actionHole(side, safe);

        expect(hole.width, greaterThanOrEqualTo(96));
        expect(hole.height, greaterThanOrEqualTo(96));
      }
    });

    test('is inside the safe zone', () {
      for (final side in JoystickSide.values) {
        final hole = model.actionHole(side, safe);

        expect(hole.left, greaterThanOrEqualTo(safe.left));
        expect(hole.right, lessThanOrEqualTo(safe.right));
        expect(hole.bottom, lessThanOrEqualTo(safe.bottom));
      }
    });
  });

  group('the sizes of the controls', () {
    test(
      'are at least 48 dp, as the GDD asks of everything that is touched',
      () {
        expect(rules.joystickBaseDp, greaterThanOrEqualTo(48));
        expect(rules.joystickThumbDp, greaterThanOrEqualTo(48));
      },
    );
  });
}
