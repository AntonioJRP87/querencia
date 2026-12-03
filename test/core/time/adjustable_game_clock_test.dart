import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/time/adjustable_game_clock.dart';
import 'package:querencia/core/time/game_clock.dart';

import '../../support/fake_game_clock.dart';

void main() {
  final start = DateTime(2026, 3, 10, 12);

  late FakeGameClock base;
  late List<(int, Duration)> changes;

  setUp(() {
    base = FakeGameClock(start);
    changes = [];
  });

  AdjustableGameClock clock({
    int speed = 1,
    Duration offset = Duration.zero,
  }) => AdjustableGameClock(
    base: base,
    speed: speed,
    offset: offset,
    onChanged: (s, o) => changes.add((s, o)),
  );

  test('is a game clock', () {
    expect(clock(), isA<GameClock>());
  });

  group('by default', () {
    test('runs at the speed of the base clock with no offset', () {
      final c = clock();

      expect(c.speed, 1);
      expect(c.offset, Duration.zero);
      expect(c.now(), start);
      base.advance(const Duration(minutes: 5));
      expect(c.now(), start.add(const Duration(minutes: 5)));
    });

    test('creating it does not report a change', () {
      clock(speed: 60, offset: const Duration(days: 1));

      expect(changes, isEmpty);
    });
  });

  group('speed', () {
    test('x60: a minute of the base clock is an hour of game time', () {
      final c = clock()..setSpeed(60);

      base.advance(const Duration(minutes: 1));

      expect(c.now(), start.add(const Duration(hours: 1)));
    });

    test('x1440: a minute of the base clock is a day of game time', () {
      final c = clock()..setSpeed(1440);

      base.advance(const Duration(minutes: 1));

      expect(c.now(), start.add(const Duration(days: 1)));
    });

    test('x1 goes back to real speed', () {
      final c = clock()..setSpeed(60);
      base.advance(const Duration(minutes: 1));

      c.setSpeed(1);
      final atChange = c.now();
      base.advance(const Duration(minutes: 10));

      expect(atChange, start.add(const Duration(hours: 1)));
      expect(c.now(), atChange.add(const Duration(minutes: 10)));
    });

    test('changing the speed never makes the time jump', () {
      final c = clock()..setSpeed(60);
      base.advance(const Duration(minutes: 2));
      final before = c.now();

      c.setSpeed(1440);

      expect(c.now(), before);
      base.advance(const Duration(minutes: 1));
      expect(c.now(), before.add(const Duration(days: 1)));
    });

    test('setting the same speed again changes nothing', () {
      final c = clock()..setSpeed(60);
      base.advance(const Duration(minutes: 1));
      final before = c.now();

      c.setSpeed(60);

      expect(c.now(), before);
    });

    test('a speed that is not x1, x60 or x1440 is rejected', () {
      final c = clock();

      expect(() => c.setSpeed(5), throwsArgumentError);
      expect(() => c.setSpeed(0), throwsArgumentError);
      expect(() => c.setSpeed(-60), throwsArgumentError);
      expect(c.speed, 1);
      expect(changes, isEmpty);
    });

    test('the allowed speeds are listed', () {
      expect(AdjustableGameClock.speeds, [1, 60, 1440]);
    });
  });

  group('skipping days', () {
    test('three days ahead adds three days', () {
      final c = clock()..skipDays(3);

      expect(c.now(), start.add(const Duration(days: 3)));
      base.advance(const Duration(minutes: 5));
      expect(c.now(), start.add(const Duration(days: 3, minutes: 5)));
    });

    test('skips add up', () {
      final c = clock()
        ..skipDays(1)
        ..skipDays(2);

      expect(c.now(), start.add(const Duration(days: 3)));
    });

    test('works while the time is accelerated', () {
      final c = clock()..setSpeed(60);
      base.advance(const Duration(minutes: 1));

      c.skipDays(2);

      expect(c.now(), start.add(const Duration(days: 2, hours: 1)));
      base.advance(const Duration(minutes: 1));
      expect(c.now(), start.add(const Duration(days: 2, hours: 2)));
    });

    test('zero or negative days are rejected: the time only goes forward', () {
      final c = clock();

      expect(() => c.skipDays(0), throwsArgumentError);
      expect(() => c.skipDays(-1), throwsArgumentError);
      expect(c.now(), start);
      expect(changes, isEmpty);
    });
  });

  group('the state', () {
    test('the offset is the game time minus the base time, now', () {
      final c = clock()..setSpeed(60);
      base.advance(const Duration(minutes: 1));

      expect(c.offset, const Duration(minutes: 59));
    });

    test('a skip shows in the offset', () {
      final c = clock()..skipDays(3);

      expect(c.offset, const Duration(days: 3));
    });

    test('a change reports the speed and the offset at that moment', () {
      final c = clock()..setSpeed(60);
      base.advance(const Duration(minutes: 1));
      c
        ..skipDays(1)
        ..setSpeed(1440);

      expect(changes, [
        (60, Duration.zero),
        (60, const Duration(days: 1, minutes: 59)),
        (1440, const Duration(days: 1, minutes: 59)),
      ]);
    });
  });

  group('restoring a saved state', () {
    test('starts with the saved speed and offset', () {
      final c = clock(speed: 60, offset: const Duration(days: 2));

      expect(c.speed, 60);
      expect(c.now(), start.add(const Duration(days: 2)));
      base.advance(const Duration(minutes: 1));
      expect(c.now(), start.add(const Duration(days: 2, hours: 1)));
    });

    test('the state it reports can be used to restore the same state', () {
      final first = clock()
        ..setSpeed(1440)
        ..skipDays(1);
      base.advance(const Duration(minutes: 1));

      final restored = AdjustableGameClock(
        base: base,
        speed: first.speed,
        offset: first.offset,
      );

      expect(restored.now(), first.now());
    });

    test('a saved speed that is not allowed becomes x1', () {
      final c = clock(speed: 7, offset: const Duration(hours: 5));

      expect(c.speed, 1);
      expect(c.now(), start.add(const Duration(hours: 5)));
    });

    test('works without a listener', () {
      final c = AdjustableGameClock(base: base)
        ..setSpeed(60)
        ..skipDays(1);

      expect(c.speed, 60);
    });
  });

  group('restore', () {
    test('applies a speed and an offset to a clock that already runs', () {
      final c = clock()
        ..skipDays(5)
        ..restore(speed: 60, offset: const Duration(days: 2));

      expect(c.speed, 60);
      expect(c.now(), start.add(const Duration(days: 2)));
      base.advance(const Duration(minutes: 1));
      expect(c.now(), start.add(const Duration(days: 2, hours: 1)));
    });

    test('does not report a change: it is not something the team did', () {
      final c = clock()..restore(speed: 1440, offset: const Duration(days: 1));

      expect(changes, isEmpty);
      expect(c.speed, 1440);
    });

    test('a speed that is not allowed becomes x1', () {
      final c = clock()..restore(speed: 9, offset: const Duration(hours: 1));

      expect(c.speed, 1);
      expect(c.now(), start.add(const Duration(hours: 1)));
    });

    test('counts the acceleration from the moment of restoring', () {
      final c = clock();
      base.advance(const Duration(minutes: 10));

      c.restore(speed: 60, offset: Duration.zero);

      expect(c.now(), base.now());
      base.advance(const Duration(minutes: 1));
      expect(c.now(), base.now().add(const Duration(minutes: 59)));
    });
  });

  group('reportState', () {
    test('reports the speed and the offset it has now, accelerated progress '
        'included', () {
      final c = clock()..setSpeed(60);
      changes.clear();
      base.advance(const Duration(minutes: 1));

      c.reportState();

      expect(changes, [(60, const Duration(minutes: 59))]);
    });

    test('changes nothing in the clock', () {
      final c = clock()..setSpeed(1440);
      base.advance(const Duration(minutes: 1));
      final before = c.now();

      c.reportState();

      expect(c.now(), before);
      expect(c.speed, 1440);
    });

    test('works without a listener', () {
      expect(
        () => AdjustableGameClock(base: base).reportState(),
        returnsNormally,
      );
    });
  });
}
