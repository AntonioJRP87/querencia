import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/time/catch_up.dart';
import 'package:querencia/core/time/time_rules.dart';

void main() {
  const rules = TimeRules(
    stepMinutes: 15,
    maxCatchUpDays: 60,
    autosaveSeconds: 30,
  );
  final last = DateTime(2026, 3, 10, 12);

  CatchUp after(Duration elapsed, {TimeRules withRules = rules}) =>
      calculateCatchUp(last.add(elapsed), last, withRules);

  group('calculateCatchUp', () {
    test(
      'first opening: there is no last played time, nothing is simulated',
      () {
        final result = calculateCatchUp(DateTime(2026, 3, 10), null, rules);

        expect(result, const CatchUp.none());
        expect(result.previousLastPlayedAt, isNull);
        expect(result.elapsed, Duration.zero);
        expect(result.steps, 0);
        expect(result.wasCapped, isFalse);
        expect(result.clockWentBack, isFalse);
      },
    );

    test('0 minutes: no steps', () {
      final result = after(Duration.zero);

      expect(result.previousLastPlayedAt, last);
      expect(result.elapsed, Duration.zero);
      expect(result.steps, 0);
      expect(result.clockWentBack, isFalse);
    });

    test('14 minutes: less than a step, so 0 steps', () {
      final result = after(const Duration(minutes: 14));

      expect(result.steps, 0);
      expect(result.elapsed, const Duration(minutes: 14));
    });

    test('14 minutes and 59 seconds is still 0 steps', () {
      expect(after(const Duration(minutes: 14, seconds: 59)).steps, 0);
    });

    test('15 minutes: exactly 1 step', () {
      expect(after(const Duration(minutes: 15)).steps, 1);
    });

    test('29 minutes: 1 step, the rest is dropped', () {
      expect(after(const Duration(minutes: 29)).steps, 1);
    });

    test('30 minutes: 2 steps', () {
      expect(after(const Duration(minutes: 30)).steps, 2);
    });

    test('59 days: 5664 steps and not capped', () {
      final result = after(const Duration(days: 59));

      expect(result.steps, 59 * 24 * 4);
      expect(result.elapsed, const Duration(days: 59));
      expect(result.wasCapped, isFalse);
    });

    test('exactly 60 days: the limit is reached but not exceeded', () {
      final result = after(const Duration(days: 60));

      expect(result.steps, 60 * 24 * 4);
      expect(result.wasCapped, isFalse);
    });

    test('61 days: only 60 are simulated and the result is capped', () {
      final result = after(const Duration(days: 61));

      expect(result.elapsed, const Duration(days: 60));
      expect(result.steps, 60 * 24 * 4);
      expect(result.wasCapped, isTrue);
    });

    test('a very long absence is capped the same way', () {
      final result = after(const Duration(days: 4000));

      expect(result.elapsed, const Duration(days: 60));
      expect(result.wasCapped, isTrue);
    });

    test('the device clock went back: zero time and no negative steps', () {
      final result = calculateCatchUp(
        last.subtract(const Duration(hours: 3)),
        last,
        rules,
      );

      expect(result.previousLastPlayedAt, last);
      expect(result.elapsed, Duration.zero);
      expect(result.steps, 0);
      expect(result.wasCapped, isFalse);
      expect(result.clockWentBack, isTrue);
    });

    test('a clock set back by one second counts as going back', () {
      final result = calculateCatchUp(
        last.subtract(const Duration(seconds: 1)),
        last,
        rules,
      );

      expect(result.clockWentBack, isTrue);
      expect(result.steps, 0);
    });

    test('the step and the limit come from the rules, not from the code', () {
      const other = TimeRules(
        stepMinutes: 10,
        maxCatchUpDays: 2,
        autosaveSeconds: 5,
      );

      expect(after(const Duration(minutes: 35), withRules: other).steps, 3);

      final capped = after(const Duration(days: 3), withRules: other);
      expect(capped.elapsed, const Duration(days: 2));
      expect(capped.steps, 2 * 24 * 6);
      expect(capped.wasCapped, isTrue);
    });
  });

  group('CatchUp', () {
    test('compares by value', () {
      expect(
        after(const Duration(minutes: 20)),
        after(const Duration(minutes: 20)),
      );
      expect(
        after(const Duration(minutes: 20)),
        isNot(after(const Duration(minutes: 40))),
      );
    });
  });
}
