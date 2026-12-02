import 'dart:async';

import 'package:querencia/core/time/ticker.dart';

/// A [Ticker] that only emits when the test calls [tick].
class FakeTicker implements Ticker {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  /// Intervals requested by the code under test, in order.
  final List<Duration> intervals = [];

  /// Whether someone is listening to the ticks.
  bool get hasListener => _controller.hasListener;

  @override
  Stream<void> every(Duration interval) {
    intervals.add(interval);
    return _controller.stream;
  }

  /// Emits one tick.
  void tick() => _controller.add(null);

  /// Closes the ticker.
  Future<void> close() => _controller.close();
}
