import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/action_candidate.dart';
import 'package:querencia/features/controls/domain/entities/action_press.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/footprint.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/services/action_button_model.dart';
import 'package:querencia/features/controls/domain/services/action_zone.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';

void main() {
  const safe = ScreenRect(left: 32, top: 8, right: 768, bottom: 352);
  final hole = const ActionZone(96).hole(JoystickSide.left, safe);
  const useAction = ActionLabel(id: 'use', textKey: 'actionUse');
  const inside = ScreenPoint(x: 720, y: 304);
  const outside = ScreenPoint(x: 400, y: 100);

  const house = ActionCandidate(
    id: '7',
    definition: ActionDefinition(
      objectName: 'casa',
      id: 'enter',
      textKey: 'actionEnter',
      reach: ActionReach.object,
    ),
    footprint: Footprint.circle(centre: MapPoint(x: 1, y: 1), radius: 0),
    depth: 0,
  );
  const mushroom = ActionCandidate(
    id: '61',
    definition: ActionDefinition(
      objectName: 'seta',
      id: 'pickUp',
      textKey: 'actionPickUp',
      reach: ActionReach.object,
    ),
    footprint: Footprint.circle(centre: MapPoint(x: 2, y: 2), radius: 0),
    depth: 0,
  );

  ActionButtonModel model() => ActionButtonModel(useAction);

  test('nothing is pressed at the start', () {
    expect(model().isDown, isFalse);
  });

  test('down sinks the button; nothing is done until the finger rises', () {
    final m = model()..down(1, target: house);
    expect(m.isDown, isTrue);
  });

  test('up inside the hole presses once, with the target of the down', () {
    final m = model()..down(1, target: house);
    final pressed = m.up(1, inside, hole);
    expect(pressed, const ActionPressed(actionId: 'enter', target: house));
    expect(m.isDown, isFalse);
  });

  test('the target is the one captured at down, not a later one', () {
    final m = model()..down(1, target: house);
    // The target of the game changes while the finger is down: the model has
    // no way to know it, which is the point.
    final pressed = m.up(1, inside, hole);
    expect(pressed?.target, house);
    expect(pressed?.target, isNot(mushroom));
  });

  test('with no target the action is use, with no target', () {
    final m = model()..down(1);
    final pressed = m.up(1, inside, hole);
    expect(pressed, const ActionPressed(actionId: 'use'));
    expect(pressed?.target, isNull);
  });

  test('up on the exact border of the hole still presses', () {
    final m = model()..down(1, target: house);
    final pressed = m.up(1, ScreenPoint(x: hole.right, y: hole.bottom), hole);
    expect(pressed, isNotNull);
  });

  test('held: one action, at release, and no more', () {
    final m = model()..down(1, target: house);
    for (var i = 0; i < 20; i++) {
      expect(m.moved(1, inside, hole), isFalse);
    }
    expect(m.isDown, isTrue);
    expect(m.up(1, inside, hole), isNotNull);
    expect(m.up(1, inside, hole), isNull);
  });

  test('the first finger counts; a second one is ignored', () {
    final m = model()
      ..down(1, target: house)
      ..down(2, target: mushroom);
    expect(m.up(2, inside, hole), isNull);
    expect(m.isDown, isTrue);
    final pressed = m.up(1, inside, hole);
    expect(pressed?.target, house);
  });

  test(
    'a finger that comes in sliding does not press (it never went down)',
    () {
      final m = model();
      expect(m.moved(5, inside, hole), isFalse);
      expect(m.up(5, inside, hole), isNull);
      expect(m.isDown, isFalse);
    },
  );

  test('a finger that leaves the hole is discarded: no action, button up', () {
    final m = model()..down(1, target: house);
    expect(m.moved(1, outside, hole), isTrue);
    expect(m.isDown, isFalse);
    // Coming back and lifting does not press either.
    m.moved(1, inside, hole);
    expect(m.up(1, inside, hole), isNull);
  });

  test('up outside the hole presses nothing', () {
    final m = model()..down(1, target: house);
    expect(m.up(1, outside, hole), isNull);
    expect(m.isDown, isFalse);
  });

  test('after a discarded finger another one can press', () {
    final m = model()
      ..down(1, target: house)
      ..moved(1, outside, hole)
      ..down(2, target: mushroom);
    expect(m.up(2, inside, hole)?.target, mushroom);
  });

  test('cancel: button up, no action, nothing registered', () {
    final m = model()
      ..down(1, target: house)
      ..cancel();
    expect(m.isDown, isFalse);
    expect(m.up(1, inside, hole), isNull);
  });

  test('cancel with nothing pressed is harmless', () {
    final m = model()..cancel();
    expect(m.isDown, isFalse);
  });

  test('a finger that is not the first one cannot discard it', () {
    final m = model()..down(1, target: house);
    expect(m.moved(2, outside, hole), isFalse);
    expect(m.isDown, isTrue);
  });
}
