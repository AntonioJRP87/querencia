import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/domain/services/frame_clock.dart';

void main() {
  const frame = Duration(microseconds: 83334); // a little over 1/12 s

  test('starts on the first frame', () {
    final clock = FrameClock(fps: 12);
    expect(clock.frame, 0);
  });

  test('moves one frame every 1/12 s at normal speed', () {
    final clock = FrameClock(fps: 12);
    expect(clock.advance(const Duration(milliseconds: 80), frameCount: 8), 0);
    expect(clock.advance(const Duration(milliseconds: 10), frameCount: 8), 1);
    expect(clock.advance(frame, frameCount: 8), 2);
  });

  test('loops back to the first frame after the last one', () {
    final clock = FrameClock(fps: 12);
    for (var i = 0; i < 7; i++) {
      clock.advance(frame, frameCount: 8);
    }
    expect(clock.frame, 7);
    expect(clock.advance(frame, frameCount: 8), 0);
    expect(clock.advance(frame, frameCount: 8), 1);
  });

  test('a long step wraps around as many times as it needs', () {
    final clock = FrameClock(fps: 12);
    // 2.5 s = 30 frames; 30 % 8 = 6.
    expect(clock.advance(const Duration(milliseconds: 2510), frameCount: 8), 6);
  });

  test('plays faster or slower with the playback speed', () {
    final fast = FrameClock(fps: 12);
    final slow = FrameClock(fps: 12);
    const second = Duration(seconds: 1);
    expect(fast.advance(second, frameCount: 100, playback: 1.2), 14);
    expect(slow.advance(second, frameCount: 100, playback: 0.8), 9);
  });

  test('keeps the fractions of a frame between steps', () {
    final clock = FrameClock(fps: 12);
    // 10 steps of 10 ms are 100 ms: 1.2 frames, and none of them was lost.
    for (var i = 0; i < 10; i++) {
      clock.advance(const Duration(milliseconds: 10), frameCount: 8);
    }
    expect(clock.frame, 1);
  });

  test('a clock that is not advanced does not move (paused)', () {
    final clock = FrameClock(fps: 12)
      ..advance(const Duration(milliseconds: 300), frameCount: 8);
    final before = clock.frame;
    expect(clock.advance(Duration.zero, frameCount: 8), before);
    expect(clock.frame, before);
  });

  test('a step that goes back in time is ignored', () {
    final clock = FrameClock(fps: 12)
      ..advance(const Duration(milliseconds: 300), frameCount: 8);
    final before = clock.frame;
    expect(
      clock.advance(const Duration(milliseconds: -500), frameCount: 8),
      before,
    );
  });

  test(
    'a playback that is not a number or is negative plays at normal speed',
    () {
      for (final bad in [double.nan, -1.0, double.infinity]) {
        final clock = FrameClock(fps: 12);
        expect(
          clock.advance(
            const Duration(seconds: 1),
            frameCount: 100,
            playback: bad,
          ),
          12,
          reason: '$bad',
        );
      }
    },
  );

  test('reset goes back to the first frame', () {
    final clock = FrameClock(fps: 12)
      ..advance(const Duration(milliseconds: 500), frameCount: 8);
    expect(clock.frame, isNot(0));
    clock.reset();
    expect(clock.frame, 0);
    expect(clock.advance(const Duration(milliseconds: 50), frameCount: 8), 0);
  });

  test('a shorter animation than the one before wraps to its own length', () {
    final clock = FrameClock(fps: 12)
      ..advance(const Duration(seconds: 1), frameCount: 48); // frame 12
    expect(clock.advance(Duration.zero, frameCount: 8), 4); // 12 % 8
  });

  test('an animation with no frames stays on 0', () {
    final clock = FrameClock(fps: 12);
    expect(clock.advance(const Duration(seconds: 1), frameCount: 0), 0);
  });

  test('a rate that is not above zero is a programming error', () {
    expect(() => FrameClock(fps: 0), throwsArgumentError);
  });
}
