import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/services/weather_random.dart';

List<double> _draws(int seed, int dayNumber, [int count = 4]) {
  final random = WeatherRandom(seed: seed, dayNumber: dayNumber);
  return [for (var i = 0; i < count; i++) random.nextDouble()];
}

void main() {
  group('WeatherRandom (plan 4.1, RNF-3)', () {
    test('the same seed and day give the same numbers', () {
      expect(_draws(12345, 20820), _draws(12345, 20820));
    });

    test('another day or another seed give other numbers', () {
      expect(_draws(12345, 20821), isNot(_draws(12345, 20820)));
      expect(_draws(54321, 20820), isNot(_draws(12345, 20820)));
    });

    test('gives numbers from 0 (included) to 1 (not included)', () {
      for (var day = 0; day < 500; day++) {
        for (final value in _draws(7, day, 8)) {
          expect(value, inInclusiveRange(0, 1));
          expect(value, lessThan(1));
        }
      }
    });

    test('accepts seeds and days of more than 32 bits, or below 0, by '
        'keeping their 32 low bits', () {
      expect(_draws(12345 + (1 << 32), 20820), _draws(12345, 20820));
      expect(_draws(-1, -5), _draws(0xFFFFFFFF, 0xFFFFFFFB));
    });
  });
}
