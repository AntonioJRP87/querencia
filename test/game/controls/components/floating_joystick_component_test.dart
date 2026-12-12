import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/services/joystick_model.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/game/controls/components/floating_joystick_component.dart';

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

  /// A canvas of 800 × 360 dp with the safe zone of the GDD.
  const safe = ScreenRect(left: 32, top: 8, right: 768, bottom: 352);

  FloatingJoystickComponent joystick({
    JoystickSide side = JoystickSide.left,
    ScreenRect area = safe,
  }) => FloatingJoystickComponent(model: model, side: side, safeArea: area);

  ScreenPoint at(double x, double y) => ScreenPoint(x: x, y: y);

  ScreenRect boxOf(FloatingJoystickComponent j) => ScreenRect(
    left: j.position.x - j.size.x / 2,
    top: j.position.y - j.size.y / 2,
    right: j.position.x + j.size.x / 2,
    bottom: j.position.y + j.size.y / 2,
  );

  bool overlaps(ScreenRect a, ScreenRect b) =>
      a.left < b.right &&
      b.left < a.right &&
      a.top < b.bottom &&
      b.top < a.bottom;

  group('at rest', () {
    test('has the base of the rules, 112 dp, and is centred on its place', () {
      final j = joystick();

      expect(j.size.x, 112);
      expect(j.size.y, 112);
      expect(j.anchor, Anchor.center);
    });

    test('has the thumb of the rules, 48 dp', () {
      expect(joystick().thumbDiameter, 48);
    });

    test('is in the corner of the left side, by default', () {
      final j = joystick();

      expect(j.side, JoystickSide.left);
      expect(j.position.x, 96);
      expect(j.position.y, 288);
    });

    test('is in the corner of the right side when it is on the right', () {
      final j = joystick(side: JoystickSide.right);

      expect(j.position.x, 704);
      expect(j.position.y, 288);
    });

    test('has the opacity of the rules and is not shown', () {
      final j = joystick();

      expect(j.opacity, 0.4);
      expect(j.isShown, isFalse);
    });

    test('has the thumb in the middle and nothing to say', () {
      final j = joystick();

      expect(j.thumbOffset, at(0, 0));
      expect(j.reading.tilt, 0);
      expect(j.reading.direction, at(0, 0));
    });

    test('is inside the safe zone, on both sides', () {
      for (final side in JoystickSide.values) {
        final box = boxOf(joystick(side: side));

        expect(box.left, greaterThanOrEqualTo(safe.left));
        expect(box.right, lessThanOrEqualTo(safe.right));
        expect(box.top, greaterThanOrEqualTo(safe.top));
        expect(box.bottom, lessThanOrEqualTo(safe.bottom));
      }
    });

    test('is inside its rest zone, and does not take the hole of the action '
        'button', () {
      for (final side in JoystickSide.values) {
        final box = boxOf(joystick(side: side));
        final rest = model.restZone(side, safe);
        final hole = model.actionHole(side, safe);

        expect(box.left, greaterThanOrEqualTo(rest.left));
        expect(box.right, lessThanOrEqualTo(rest.right));
        expect(box.top, greaterThanOrEqualTo(rest.top));
        expect(box.bottom, lessThanOrEqualTo(rest.bottom));
        expect(overlaps(box, hole), isFalse, reason: '$side');
      }
    });

    test('can be drawn', () {
      final recorder = PictureRecorder();

      joystick().render(Canvas(recorder));

      expect(recorder.endRecording(), isNotNull);
    });
  });

  group('when it is shown', () {
    test('is centred where the finger went down, with full opacity', () {
      final j = joystick()..show(origin: at(300, 200), offset: at(0, 0));

      expect(j.isShown, isTrue);
      expect(j.position.x, 300);
      expect(j.position.y, 200);
      expect(j.opacity, 1);
    });

    test('has the thumb at the offset of the finger, and says its tilt', () {
      final j = joystick()..show(origin: at(300, 200), offset: at(16, 0));

      expect(j.thumbOffset, at(16, 0));
      expect(j.reading.tilt, 0.5);
      expect(j.reading.direction, at(1, 0));
    });

    test('shown by a drag has the thumb on the finger already', () {
      final j = joystick()..show(origin: at(300, 200), offset: at(9, 0));

      expect(j.thumbOffset, at(9, 0));
    });

    test('moves the thumb with the finger', () {
      final j = joystick()
        ..show(origin: at(300, 200), offset: at(0, 0))
        ..move(offset: at(20, -10));

      expect(j.thumbOffset.x, closeTo(20 / 22.360679 * 22.360679, 1e-6));
      expect(j.reading.tilt, closeTo(22.360679775 / 32, 1e-6));
    });

    test(
      'never lets the thumb out of the base, however far the finger goes',
      () {
        final j = joystick()
          ..show(origin: at(300, 200), offset: at(0, 0))
          ..move(offset: at(400, -300));

        final length =
            j.thumbOffset.x * j.thumbOffset.x +
            j.thumbOffset.y * j.thumbOffset.y;
        expect(length, closeTo(32 * 32, 1e-6));
        expect(j.reading.tilt, 1);
      },
    );

    test('goes on moving after the finger leaves the zone', () {
      final j = joystick()
        ..show(origin: at(100, 300), offset: at(0, 0))
        ..move(offset: at(600, -280));

      expect(j.isShown, isTrue);
      expect(j.reading.tilt, 1);
    });

    test('keeps the base where it was when the finger moves', () {
      final j = joystick()
        ..show(origin: at(300, 200), offset: at(0, 0))
        ..move(offset: at(50, 50));

      expect(j.position.x, 300);
      expect(j.position.y, 200);
    });

    test('has the whole base inside the safe zone when the touch is near an '
        'edge', () {
      final j = joystick()..show(origin: at(10, 350), offset: at(0, 0));

      final box = boxOf(j);
      expect(box.left, greaterThanOrEqualTo(safe.left));
      expect(box.bottom, lessThanOrEqualTo(safe.bottom));
      expect(j.position.x, 88);
      expect(j.position.y, 296);
    });

    test(
      'reads the finger from the centre that was moved, not from the touch',
      () {
        // The touch is at (10, 350) and the base is put at (88, 296): the
        // finger is 78 dp to the left and 54 below the centre: far past the
        // edge.
        final j = joystick()..show(origin: at(10, 350), offset: at(0, 0));

        expect(j.reading.tilt, 1);
        expect(j.reading.direction.x, lessThan(0));
        expect(j.reading.direction.y, greaterThan(0));
      },
    );

    test('shows again from the new touch if it is shown twice', () {
      final j = joystick()
        ..show(origin: at(300, 200), offset: at(0, 0))
        ..show(origin: at(500, 220), offset: at(0, 0));

      expect(j.position.x, 500);
      expect(j.position.y, 220);
      expect(j.reading.tilt, 0);
    });
  });

  group('when the finger is lifted', () {
    test('goes back to its place of rest, faint and with the thumb in the '
        'middle', () {
      final j = joystick()
        ..show(origin: at(300, 200), offset: at(0, 0))
        ..move(offset: at(20, 0))
        ..release();

      expect(j.isShown, isFalse);
      expect(j.position.x, 96);
      expect(j.position.y, 288);
      expect(j.opacity, 0.4);
      expect(j.thumbOffset, at(0, 0));
      expect(j.reading.tilt, 0);
    });

    test('releasing it at rest does nothing', () {
      final j = joystick()..release();

      expect(j.isShown, isFalse);
      expect(j.position.x, 96);
    });

    test('can be shown again afterwards', () {
      final j = joystick()
        ..show(origin: at(300, 200), offset: at(0, 0))
        ..release()
        ..show(origin: at(250, 250), offset: at(0, 0));

      expect(j.isShown, isTrue);
      expect(j.position.x, 250);
    });

    test('moving a thumb that is not shown does nothing', () {
      final j = joystick()..move(offset: at(20, 0));

      expect(j.thumbOffset, at(0, 0));
      expect(j.isShown, isFalse);
    });
  });

  group('the side', () {
    test('changed while at rest moves it to the other corner', () {
      final j = joystick()..side = JoystickSide.right;

      expect(j.side, JoystickSide.right);
      expect(j.position.x, 704);
      expect(j.position.y, 288);
    });

    test('changed while it is shown waits until the finger is lifted', () {
      final j = joystick()
        ..show(origin: at(300, 200), offset: at(0, 0))
        ..side = JoystickSide.right;

      expect(j.position.x, 300);
      expect(j.isShown, isTrue);

      j.release();
      expect(j.position.x, 704);
    });

    test('is the same when it is set to the one it has', () {
      final j = joystick()..side = JoystickSide.left;

      expect(j.position.x, 96);
    });
  });

  group('the layout', () {
    test('is made again with the new safe zone at rest', () {
      final j = joystick(side: JoystickSide.right)
        ..layout(const ScreenRect(left: 32, top: 8, right: 808, bottom: 352));

      // A canvas of 840 dp: the corner is 40 dp further to the right.
      expect(j.position.x, 744);
      expect(j.position.y, 288);
    });

    test(
      'keeps the place of the joystick that is shown, inside the new zone',
      () {
        final j = joystick()
          ..show(origin: at(300, 200), offset: at(0, 0))
          ..layout(const ScreenRect(left: 32, top: 8, right: 808, bottom: 352));

        expect(j.isShown, isTrue);
        expect(j.position.x, 300);
      },
    );

    test('puts back inside a smaller safe zone a joystick that is shown', () {
      final j = joystick()
        ..show(origin: at(700, 330), offset: at(0, 0))
        ..layout(const ScreenRect(left: 32, top: 8, right: 600, bottom: 300));

      final box = boxOf(j);
      expect(box.right, lessThanOrEqualTo(600));
      expect(box.bottom, lessThanOrEqualTo(300));
    });
  });
}
