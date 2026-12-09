/// The frame that an animation is on, advanced by the time that passes.
///
/// It plays in a loop at the frames per second of the rules, faster or slower
/// by a playback speed. It keeps the fractions of a frame between steps, so
/// that many small steps add up to the same as one big one. To pause, nothing
/// is advanced: it does not read any clock of its own (spec 008, RF-5, RF-6).
class FrameClock {
  /// Creates a clock that plays [fps] frames per second.
  FrameClock({required this.fps}) {
    if (fps <= 0) throw ArgumentError.value(fps, 'fps', 'must be above 0');
  }

  /// Frames per second at normal speed.
  final int fps;

  double _position = 0;
  int _frame = 0;

  /// The frame that the animation is on now.
  int get frame => _frame;

  /// Advances the animation by [elapsed] at [playback] times the normal speed
  /// and gives the frame it is on, of an animation of [frameCount] frames.
  ///
  /// A step that is not forward is ignored, and a [playback] that is not a
  /// number or is negative counts as normal speed. An animation with no
  /// frames stays on 0.
  int advance(
    Duration elapsed, {
    required int frameCount,
    double playback = 1,
  }) {
    if (frameCount < 1) {
      _position = 0;
      return _frame = 0;
    }
    if (elapsed > Duration.zero) {
      final speed = playback.isFinite && playback >= 0 ? playback : 1;
      _position +=
          elapsed.inMicroseconds / Duration.microsecondsPerSecond * fps * speed;
    }
    _position %= frameCount;
    return _frame = _position.floor();
  }

  /// Goes back to the first frame, for when the animation changes.
  void reset() {
    _position = 0;
    _frame = 0;
  }
}
