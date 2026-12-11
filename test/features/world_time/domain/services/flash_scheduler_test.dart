import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/services/flash_scheduler.dart';

const _rules = FlashRules(
  minSeconds: 8,
  maxSeconds: 25,
  durationMs: 150,
  boost: 0.4,
);

/// The starts of the flashes in [seconds] of game at [fps].
List<double> _starts(FlashScheduler flashes, double seconds, {int fps = 60}) {
  final dt = 1 / fps;
  final starts = <double>[];
  var wasLit = false;
  for (var i = 0; i < seconds * fps; i++) {
    final lit = flashes.advance(dt);
    if (lit && !wasLit) starts.add((i + 1) * dt);
    wasLit = lit;
  }
  return starts;
}

void main() {
  group('FlashScheduler (RF-31, RNF-2)', () {
    test('the time between two flashes is drawn in [8, 25] seconds', () {
      final flashes = FlashScheduler(_rules, Random(1));
      final intervals = [
        for (var i = 0; i < 1000; i++) flashes.nextIntervalSeconds(),
      ];
      expect(intervals.reduce(min), greaterThanOrEqualTo(8));
      expect(intervals.reduce(max), lessThanOrEqualTo(25));
      // They spread over the range, not always the same.
      expect(intervals.reduce(min), lessThan(9));
      expect(intervals.reduce(max), greaterThan(24));
    });

    test('in an hour of storm the flashes come every 8 to 25 seconds and '
        'never more than 3 in a second', () {
      final starts = _starts(FlashScheduler(_rules, Random(42)), 3600);
      expect(starts.length, greaterThan(3600 / 25 - 1));
      expect(starts.length, lessThan(3600 / 8 + 1));
      for (var i = 1; i < starts.length; i++) {
        final gap = starts[i] - starts[i - 1];
        expect(gap, greaterThanOrEqualTo(8 - 1e-9));
        expect(gap, lessThanOrEqualTo(25 + 1 / 60 + 1e-9));
      }
      for (final start in starts) {
        final inASecond = starts.where((s) => s >= start && s < start + 1);
        expect(inASecond.length, lessThanOrEqualTo(3));
      }
    });

    test('a flash lasts 150 ms and raises the light by 40 %', () {
      final flashes = FlashScheduler(_rules, Random(3));
      expect(flashes.boost, 0);
      // Up to the first flash.
      var guard = 0;
      while (!flashes.advance(0.001)) {
        expect(++guard, lessThan(25001));
      }
      expect(flashes.isLit, isTrue);
      expect(flashes.boost, 0.4);
      var lit = 1;
      while (flashes.advance(0.001)) {
        lit++;
      }
      expect(lit, inInclusiveRange(149, 151));
      expect(flashes.boost, 0);
    });

    test('a long step (a frame after a pause) gives one flash at most', () {
      final flashes = FlashScheduler(_rules, Random(5));
      expect(flashes.advance(120), isTrue);
      expect(flashes.advance(0.2), isFalse);
      expect(flashes.advance(1), isFalse);
    });

    test('reset starts the wait again, without a flash', () {
      final flashes = FlashScheduler(_rules, Random(7));
      expect(flashes.advance(30), isTrue);
      flashes.reset();
      expect(flashes.isLit, isFalse);
      expect(flashes.advance(7.9), isFalse);
    });

    test('the same seed gives the same flashes', () {
      expect(
        _starts(FlashScheduler(_rules, Random(9)), 300),
        _starts(FlashScheduler(_rules, Random(9)), 300),
      );
    });
  });
}
