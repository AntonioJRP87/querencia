/// Emits a tick every given interval.
///
/// Blocs use it instead of timers, so tests can drive time by hand.
// A named single-method contract: Blocs depend on it and tests replace it.
// ignore: one_member_abstracts
abstract interface class Ticker {
  /// A stream that emits once every [interval] while someone listens.
  Stream<void> every(Duration interval);
}

/// [Ticker] backed by real periodic timers.
class SystemTicker implements Ticker {
  @override
  Stream<void> every(Duration interval) => Stream<void>.periodic(interval);
}
