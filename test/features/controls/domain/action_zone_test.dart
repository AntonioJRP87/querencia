import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/services/action_zone.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';

void main() {
  const zone = ActionZone(96);
  // A 800 x 360 canvas with the safe zone of the spec: 32 dp at the sides and
  // 8 dp above and below.
  const safe = ScreenRect(left: 32, top: 8, right: 768, bottom: 352);

  test('joystick on the left: the hole is the lower right corner', () {
    final hole = zone.hole(JoystickSide.left, safe);
    expect(hole.left, 672);
    expect(hole.right, 768);
    expect(hole.top, 256);
    expect(hole.bottom, 352);
    expect(hole.width, 96);
    expect(hole.height, 96);
  });

  test('joystick on the right: the hole is the lower left corner', () {
    final hole = zone.hole(JoystickSide.right, safe);
    expect(hole.left, 32);
    expect(hole.right, 128);
    expect(hole.top, 256);
    expect(hole.bottom, 352);
  });

  test('the hole stays inside the safe zone', () {
    for (final side in JoystickSide.values) {
      final hole = zone.hole(side, safe);
      expect(hole.left, greaterThanOrEqualTo(safe.left));
      expect(hole.right, lessThanOrEqualTo(safe.right));
      expect(hole.top, greaterThanOrEqualTo(safe.top));
      expect(hole.bottom, lessThanOrEqualTo(safe.bottom));
    }
  });

  test('another canvas size moves the hole with its safe zone', () {
    const big = ScreenRect(left: 44, top: 8, right: 1000, bottom: 440);
    final hole = zone.hole(JoystickSide.left, big);
    expect(hole.left, 904);
    expect(hole.right, 1000);
    expect(hole.top, 344);
    expect(hole.bottom, 440);
  });

  test('it is the same hole that the joystick keeps free', () {
    // Not a copy of the numbers: the joystick rest zone is bigger, the hole is
    // a corner of it.
    final hole = zone.hole(JoystickSide.left, safe);
    expect(hole.right, safe.right);
    expect(hole.bottom, safe.bottom);
  });

  group('contains (borders included)', () {
    bool inside(double x, double y, [JoystickSide side = JoystickSide.left]) =>
        zone.contains(ScreenPoint(x: x, y: y), side, safe);

    test('the centre and the four exact borders', () {
      expect(inside(720, 304), isTrue);
      expect(inside(672, 304), isTrue);
      expect(inside(768, 304), isTrue);
      expect(inside(720, 256), isTrue);
      expect(inside(720, 352), isTrue);
    });

    test('the four corners', () {
      expect(inside(672, 256), isTrue);
      expect(inside(768, 352), isTrue);
    });

    test('just outside', () {
      expect(inside(671.99, 304), isFalse);
      expect(inside(768.01, 304), isFalse);
      expect(inside(720, 255.99), isFalse);
      expect(inside(720, 352.01), isFalse);
    });

    test('follows the side', () {
      expect(inside(80, 304, JoystickSide.right), isTrue);
      expect(inside(80, 304), isFalse);
      expect(inside(720, 304, JoystickSide.right), isFalse);
    });
  });
}
