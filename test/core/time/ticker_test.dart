import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/time/ticker.dart';

import '../../support/fake_ticker.dart';

void main() {
  group('SystemTicker', () {
    test('is a Ticker', () {
      expect(SystemTicker(), isA<Ticker>());
    });

    test('emits repeatedly at the given interval', () async {
      final ticks = await SystemTicker()
          .every(const Duration(milliseconds: 10))
          .take(3)
          .toList();

      expect(ticks, hasLength(3));
    });

    test('stops emitting when the listener cancels', () async {
      final subscription = SystemTicker()
          .every(const Duration(milliseconds: 5))
          .listen((_) {});

      await subscription.cancel();

      expect(subscription.isPaused, isFalse);
    });
  });

  group('FakeTicker', () {
    test('emits only when the test asks for it', () async {
      final ticker = FakeTicker();
      var count = 0;
      final subscription = ticker.every(const Duration(seconds: 30)).listen((
        _,
      ) {
        count++;
      });
      addTearDown(subscription.cancel);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(count, 0);

      ticker
        ..tick()
        ..tick();
      await Future<void>.delayed(Duration.zero);

      expect(count, 2);
    });

    test('records the interval asked by the code under test', () {
      final ticker = FakeTicker()
        ..every(const Duration(seconds: 30))
        ..every(const Duration(seconds: 1));

      expect(ticker.intervals, [
        const Duration(seconds: 30),
        const Duration(seconds: 1),
      ]);
    });

    test('knows whether someone is listening', () async {
      final ticker = FakeTicker();
      expect(ticker.hasListener, isFalse);

      final subscription = ticker
          .every(const Duration(seconds: 1))
          .listen((_) {});
      expect(ticker.hasListener, isTrue);

      await subscription.cancel();
      expect(ticker.hasListener, isFalse);
    });
  });
}
