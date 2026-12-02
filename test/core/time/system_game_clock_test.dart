import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/system_game_clock.dart';

void main() {
  group('SystemGameClock', () {
    test('is a GameClock', () {
      expect(SystemGameClock(), isA<GameClock>());
    });

    test('returns the local time of the device', () {
      final before = DateTime.now();
      final now = SystemGameClock().now();
      final after = DateTime.now();

      expect(now.isUtc, isFalse);
      expect(now.isBefore(before), isFalse);
      expect(now.isAfter(after), isFalse);
    });

    test('moves forward with the real time', () async {
      final clock = SystemGameClock();
      final first = clock.now();

      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(clock.now().isAfter(first), isTrue);
    });
  });
}
