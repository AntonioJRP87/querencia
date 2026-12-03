import 'package:querencia/core/time/game_clock.dart';

/// A [GameClock] for the dev tools: it runs faster than the base clock and
/// can jump days ahead.
///
/// The game time is
/// `base.now() + offset + (base.now() - anchor) * (speed - 1)`, where the
/// anchor is the moment of the last change of speed. Changing the speed
/// re-anchors the clock, so the time never jumps; skipping days only adds to
/// the offset, so the time only goes forward.
///
/// The clock keeps nothing by itself: it reports each change to [onChanged]
/// and can be created again with the same [speed] and [offset].
class AdjustableGameClock implements GameClock {
  /// Creates a clock on top of [base].
  ///
  /// It starts at the given [speed] (a speed that is not one of [speeds]
  /// becomes x1) and [offset] (game time minus base time), for example the
  /// ones saved in an earlier session. [onChanged] hears every change.
  AdjustableGameClock({
    required GameClock base,
    int speed = 1,
    this._offset = Duration.zero,
    this.onChanged,
  }) : _base = base,
       _speed = speeds.contains(speed) ? speed : 1,
       _anchor = base.now();

  /// The speeds the clock can run at: real time, x60 and x1440.
  static const List<int> speeds = [1, 60, 1440];

  /// Called after every change with the new speed and offset.
  final void Function(int speed, Duration offset)? onChanged;

  final GameClock _base;
  int _speed;
  Duration _offset;
  DateTime _anchor;

  /// How many times faster than the base clock the game time runs.
  int get speed => _speed;

  /// Game time minus base time, at this moment.
  Duration get offset => now().difference(_base.now());

  @override
  DateTime now() {
    final real = _base.now();
    return real.add(_offset + real.difference(_anchor) * (_speed - 1));
  }

  /// Runs the game time at [speed] times the real one, from now on.
  ///
  /// Throws an [ArgumentError] if [speed] is not one of [speeds].
  void setSpeed(int speed) {
    if (!speeds.contains(speed)) {
      throw ArgumentError.value(speed, 'speed', 'must be one of $speeds');
    }
    _offset = offset;
    _anchor = _base.now();
    _speed = speed;
    onChanged?.call(_speed, _offset);
  }

  /// Reports the speed and the offset the clock has right now to
  /// [onChanged], without changing anything.
  ///
  /// The offset is only reported when something changes, so the progress made
  /// at an accelerated speed since then is not in the last report. Whoever is
  /// about to rely on the game time having that progress (a simulated
  /// absence, which is written from it) calls this to have it saved too.
  void reportState() => onChanged?.call(_speed, offset);

  /// Puts the clock at [speed] and [offset] (game time minus base time), as
  /// they were saved in an earlier session.
  ///
  /// It does not report a change: restoring is not something the team did. A
  /// speed that is not one of [speeds] becomes x1.
  void restore({required int speed, required Duration offset}) {
    _speed = speeds.contains(speed) ? speed : 1;
    _offset = offset;
    _anchor = _base.now();
  }

  /// Moves the game time [days] days ahead.
  ///
  /// Throws an [ArgumentError] if [days] is not positive: the time only goes
  /// forward.
  void skipDays(int days) {
    if (days <= 0) {
      throw ArgumentError.value(days, 'days', 'must be positive');
    }
    _offset += Duration(days: days);
    onChanged?.call(_speed, offset);
  }
}
