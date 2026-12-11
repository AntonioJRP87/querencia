import 'dart:math';

import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// When the flashes of a storm happen (spec 009, RF-31, RNF-2).
///
/// The time from the start of one flash to the start of the next is drawn
/// in [FlashRules.minSeconds, FlashRules.maxSeconds] with the injected
/// [Random]. A long step (a frame after a pause) gives one flash at most,
/// so the flashes never come in a burst: with a minimum of 8 s (and never
/// below 1/3 s, which the data check enforces) there are never more than 3
/// in a second.
class FlashScheduler {
  /// Creates the scheduler, waiting for the first flash.
  FlashScheduler(this.rules, this._random) {
    reset();
  }

  /// The rules of the flashes.
  final FlashRules rules;

  final Random _random;
  double _untilNext = 0;
  double _litLeft = 0;

  /// A time between two flashes, in seconds.
  double nextIntervalSeconds() =>
      rules.minSeconds +
      _random.nextDouble() * (rules.maxSeconds - rules.minSeconds);

  /// Whether a flash is lit.
  bool get isLit => _litLeft > 0;

  /// How much the flash raises the light now: [FlashRules.boost] while it is
  /// lit, 0 if not.
  double get boost => isLit ? rules.boost : 0;

  /// Moves [dt] seconds on and tells whether a flash is lit.
  bool advance(double dt) {
    if (_litLeft > 0) _litLeft -= dt;
    _untilNext -= dt;
    if (_untilNext <= 0) {
      _litLeft = rules.durationMs / 1000;
      _untilNext = nextIntervalSeconds();
    }
    return isLit;
  }

  /// Puts out the flash and starts the wait for the next one again.
  void reset() {
    _litLeft = 0;
    _untilNext = nextIntervalSeconds();
  }
}
