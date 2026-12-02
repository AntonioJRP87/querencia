import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/time/game_clock.dart';

import '../../support/fake_game_clock.dart';

/// A piece of code that depends on the clock only through [GameClock].
class _Elapsed {
  const _Elapsed(this.clock);

  final GameClock clock;

  Duration since(DateTime moment) => clock.now().difference(moment);
}

void main() {
  group('FakeGameClock', () {
    test('starts at the given time', () {
      final clock = FakeGameClock(DateTime(2026, 3, 4, 10, 30));

      expect(clock.now(), DateTime(2026, 3, 4, 10, 30));
    });

    test('does not move on its own', () {
      final clock = FakeGameClock();

      expect(clock.now(), clock.now());
    });

    test('can be set and advanced by the test', () {
      final clock = FakeGameClock(DateTime(2026))
        ..advance(const Duration(hours: 2));
      expect(clock.now(), DateTime(2026, 1, 1, 2));

      clock.set(DateTime(2027, 6, 15));
      expect(clock.now(), DateTime(2027, 6, 15));
    });

    test('can go backwards, to test a device clock that is set back', () {
      final clock = FakeGameClock(DateTime(2026, 1, 10))
        ..set(DateTime(2026, 1, 5));

      expect(clock.now(), DateTime(2026, 1, 5));
    });
  });

  group('code that depends on GameClock', () {
    test('uses the fake clock instead of the real one', () {
      final clock = FakeGameClock(DateTime(2026, 1, 1, 12));
      final elapsed = _Elapsed(clock);

      expect(elapsed.since(DateTime(2026, 1, 1, 10)), const Duration(hours: 2));

      clock.advance(const Duration(minutes: 30));
      expect(
        elapsed.since(DateTime(2026, 1, 1, 10)),
        const Duration(hours: 2, minutes: 30),
      );
    });
  });
}
