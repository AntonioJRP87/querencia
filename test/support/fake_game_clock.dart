import 'package:querencia/core/time/game_clock.dart';

/// A [GameClock] whose time is set by the test.
class FakeGameClock implements GameClock {
  /// Creates a clock that starts at [initial] (2026-01-01 08:00 by default).
  FakeGameClock([DateTime? initial])
    : _now = initial ?? DateTime(2026, 1, 1, 8);

  DateTime _now;

  @override
  DateTime now() => _now;

  /// Sets the time, forwards or backwards.
  // ignore: use_setters_to_change_properties
  void set(DateTime time) => _now = time;

  /// Moves the time forward by [duration].
  void advance(Duration duration) => _now = _now.add(duration);
}
