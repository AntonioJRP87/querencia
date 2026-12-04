import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/game/controls/components/action_button_component.dart';

void main() {
  ActionButtonComponent button() => ActionButtonComponent(
    diameter: 88,
    idleOpacity: 0.5,
    pressDuration: const Duration(milliseconds: 80),
    actionId: 'use',
    text: 'Usar',
  );

  /// Lets [seconds] go by in steps of 10 ms, as the frames of a test.
  void advance(ActionButtonComponent b, int milliseconds) {
    for (var i = 0; i < milliseconds ~/ 10; i++) {
      b.update(0.01);
    }
  }

  test('is 88 dp, centred on its position', () {
    final b = button();
    expect(b.size, Vector2.all(88));
    expect(b.anchor, Anchor.center);
  });

  test('layout puts it in the middle of the hole', () {
    final b = button()
      ..layout(const ScreenRect(left: 672, top: 256, right: 768, bottom: 352));
    expect(b.position, Vector2(720, 304));
  });

  group('what it shows', () {
    test('with nothing in front: "Use" at half opacity', () {
      final b = button();
      expect(b.text, 'Usar');
      expect(b.actionId, 'use');
      expect(b.hasTarget, isFalse);
      expect(b.opacity, 0.5);
    });

    test('with a target: its text and icon, at full opacity', () {
      final b = button()
        ..showAction(actionId: 'enter', text: 'Entrar', hasTarget: true);
      expect(b.text, 'Entrar');
      expect(b.actionId, 'enter');
      expect(b.opacity, 1);
    });

    test('a change of target changes icon and text in one call', () {
      final b = button()
        ..showAction(actionId: 'enter', text: 'Entrar', hasTarget: true)
        ..showAction(actionId: 'pickUp', text: 'Recoger', hasTarget: true);
      expect((b.actionId, b.text), ('pickUp', 'Recoger'));
    });

    test('losing the target goes back to "Use" at half opacity', () {
      final b = button()
        ..showAction(actionId: 'enter', text: 'Entrar', hasTarget: true)
        ..showAction(actionId: 'use', text: 'Usar', hasTarget: false);
      expect((b.actionId, b.text, b.opacity), ('use', 'Usar', 0.5));
    });
  });

  group('the sink', () {
    test('is not sunk at the start', () => expect(button().isSunk, isFalse));

    test('press sinks it for 80 ms, and not a frame more', () {
      final b = button()..press();
      expect(b.isSunk, isTrue);
      advance(b, 70);
      expect(b.isSunk, isTrue);
      advance(b, 10);
      expect(b.isSunk, isFalse);
    });

    test('release raises it at once', () {
      final b = button()
        ..press()
        ..release();
      expect(b.isSunk, isFalse);
    });

    test('pressing again starts the 80 ms again', () {
      final b = button()..press();
      advance(b, 60);
      b.press();
      advance(b, 70);
      expect(b.isSunk, isTrue);
    });

    test('the opacity does not change while it is sunk', () {
      final b = button()
        ..showAction(actionId: 'enter', text: 'Entrar', hasTarget: true)
        ..press();
      expect(b.opacity, 1);
    });
  });
}
