import 'dart:math';

/// How big and how turned the pulse is at one moment.
typedef PulseFrame = ({double scale, double angle});

/// Seconds the pulse takes to grow and shrink once.
const double pulsePeriodSeconds = 2;

/// Seconds the pulse takes to turn once around.
const double rotationPeriodSeconds = 8;

/// How much the size changes up and down: 15 % around the normal size.
const double pulseAmplitude = 0.15;

/// The pulse after [seconds] of animation.
///
/// It is a pure function of the time, so the animation does not depend on how
/// the time is cut into frames. The size repeats every [pulsePeriodSeconds]
/// and the whole frame every [rotationPeriodSeconds]. Time before the start
/// still gives a valid frame.
PulseFrame pulseFrameAt(double seconds) {
  final scale = 1 + pulseAmplitude * sin(2 * pi * seconds / pulsePeriodSeconds);
  final turns = (seconds / rotationPeriodSeconds) % 1;
  return (scale: scale, angle: 2 * pi * turns);
}
