import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/game/components/pulse_animation.dart';
import 'package:querencia/game/components/pulse_component.dart';

void main() {
  group('PulseComponent', () {
    test('starts with the normal size and no turn', () {
      final component = PulseComponent();

      expect(component.scale.x, 1.0);
      expect(component.scale.y, 1.0);
      expect(component.angle, 0.0);
    });

    test('is a square of the given size', () {
      final component = PulseComponent(side: 80);

      expect(component.size.x, 80);
      expect(component.size.y, 80);
    });

    test('turns around its centre', () {
      expect(PulseComponent().anchor.x, 0.5);
      expect(PulseComponent().anchor.y, 0.5);
    });

    test('follows the animation as the frames add up', () {
      final component = PulseComponent();

      // Two seconds of play at 60 frames per second.
      for (var i = 0; i < 120; i++) {
        component.update(1 / 60);
      }

      final expected = pulseFrameAt(2);
      expect(component.scale.x, closeTo(expected.scale, 1e-9));
      expect(component.scale.y, closeTo(expected.scale, 1e-9));
      expect(component.angle, closeTo(expected.angle, 1e-9));
    });

    test('does not depend on how the time is cut into frames', () {
      final fine = PulseComponent();
      final coarse = PulseComponent();

      for (var i = 0; i < 100; i++) {
        fine.update(0.01);
      }
      for (var i = 0; i < 10; i++) {
        coarse.update(0.1);
      }

      expect(fine.scale.x, closeTo(coarse.scale.x, 1e-9));
      expect(fine.angle, closeTo(coarse.angle, 1e-9));
    });

    test('a frame of zero time changes nothing', () {
      final component = PulseComponent()..update(0.5);
      final scale = component.scale.x;
      final angle = component.angle;

      component.update(0);

      expect(component.scale.x, scale);
      expect(component.angle, angle);
    });

    test('keeps pulsing for ever: after a full cycle it is back', () {
      final component = PulseComponent();

      for (var i = 0; i < 480; i++) {
        component.update(1 / 60);
      }

      expect(component.scale.x, closeTo(1.0, 1e-9));
      expect(
        component.angle,
        anyOf(closeTo(0, 1e-6), closeTo(2 * pi, 1e-6)),
      );
    });

    test('draws with no images', () {
      final component = PulseComponent();
      final recorder = PictureRecorder();

      expect(() => component.render(Canvas(recorder)), returnsNormally);
      expect(recorder.endRecording().approximateBytesUsed, greaterThan(0));
    });
  });
}
