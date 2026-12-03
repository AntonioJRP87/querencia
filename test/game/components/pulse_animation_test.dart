import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/game/components/pulse_animation.dart';

void main() {
  const fullCycle =
      8.0; // seconds: the scale repeats every 2 and the turn every 8

  group('at the start', () {
    test('has the normal size and no turn', () {
      final frame = pulseFrameAt(0);

      expect(frame.scale, 1.0);
      expect(frame.angle, 0.0);
    });
  });

  group('after one frame (1/60 of a second)', () {
    test('has barely moved', () {
      final frame = pulseFrameAt(1 / 60);

      expect(frame.scale, closeTo(1 + 0.15 * sin(2 * pi / 120), 1e-12));
      expect(frame.scale, greaterThan(1.0));
      expect(frame.scale, lessThan(1.01));
      expect(frame.angle, closeTo(2 * pi / (60 * 8), 1e-12));
    });
  });

  group('after one second', () {
    test('is back to the normal size and an eighth of a turn', () {
      final frame = pulseFrameAt(1);

      expect(frame.scale, closeTo(1.0, 1e-9));
      expect(frame.angle, closeTo(pi / 4, 1e-12));
    });
  });

  group('the size', () {
    test('is biggest after a quarter of its period', () {
      expect(pulseFrameAt(0.5).scale, closeTo(1.15, 1e-12));
    });

    test('is smallest after three quarters of its period', () {
      expect(pulseFrameAt(1.5).scale, closeTo(0.85, 1e-12));
    });

    test('never leaves the range of the pulse', () {
      for (var i = 0; i < 2000; i++) {
        final scale = pulseFrameAt(i * 0.013).scale;
        expect(scale, inInclusiveRange(0.85, 1.15), reason: 'at ${i * 0.013}');
      }
    });
  });

  group('the turn', () {
    test('grows with time, a quarter turn every 2 seconds', () {
      expect(pulseFrameAt(2).angle, closeTo(pi / 2, 1e-12));
      expect(pulseFrameAt(4).angle, closeTo(pi, 1e-12));
      expect(pulseFrameAt(6).angle, closeTo(3 * pi / 2, 1e-12));
    });

    test('starts again after a full turn', () {
      expect(pulseFrameAt(fullCycle).angle, closeTo(0, 1e-12));
    });

    test('stays within one turn', () {
      for (var i = 0; i < 2000; i++) {
        final angle = pulseFrameAt(i * 0.031).angle;
        expect(angle, greaterThanOrEqualTo(0));
        expect(angle, lessThan(2 * pi));
      }
    });
  });

  group('is periodic', () {
    test('the whole frame repeats every full cycle', () {
      for (final seconds in [0.0, 0.3, 1.0, 2.5, 3.7, 5.1, 7.9]) {
        final now = pulseFrameAt(seconds);
        final later = pulseFrameAt(seconds + fullCycle);
        final muchLater = pulseFrameAt(seconds + 5 * fullCycle);

        expect(later.scale, closeTo(now.scale, 1e-9), reason: '$seconds');
        expect(later.angle, closeTo(now.angle, 1e-9), reason: '$seconds');
        expect(muchLater.scale, closeTo(now.scale, 1e-9), reason: '$seconds');
        expect(muchLater.angle, closeTo(now.angle, 1e-9), reason: '$seconds');
      }
    });

    test('the size repeats every 2 seconds', () {
      for (final seconds in [0.0, 0.4, 1.3, 1.9]) {
        expect(
          pulseFrameAt(seconds + 2).scale,
          closeTo(pulseFrameAt(seconds).scale, 1e-9),
        );
      }
    });
  });

  test('is pure: the same time always gives the same frame', () {
    expect(pulseFrameAt(3.21), pulseFrameAt(3.21));
  });

  test('a time before the start still gives a valid frame', () {
    final frame = pulseFrameAt(-0.5);

    expect(frame.scale, closeTo(0.85, 1e-12));
    expect(frame.angle, closeTo(2 * pi * 15 / 16, 1e-12));
  });
}
