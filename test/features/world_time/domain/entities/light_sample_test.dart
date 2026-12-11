import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/world_time/domain/entities/light_sample.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

void main() {
  group('LightSample', () {
    test('comes from a light point, with each component of the colour '
        'from 0 to 255', () {
      final sample = LightSample.of(
        const LightPoint(rgb: 0xFF8040, intensity: 0.5),
      );
      expect(sample, const LightSample(r: 255, g: 128, b: 64, intensity: 0.5));
    });

    test('lerp mixes each component of the colour and the intensity on '
        'its own (RF-13)', () {
      const from = LightSample(r: 0, g: 100, b: 200, intensity: 1);
      const to = LightSample(r: 255, g: 50, b: 200, intensity: 0.5);

      expect(LightSample.lerp(from, to, 0), from);
      expect(LightSample.lerp(from, to, 1), to);
      expect(
        LightSample.lerp(from, to, 0.5),
        const LightSample(r: 127.5, g: 75, b: 200, intensity: 0.75),
      );
      expect(
        LightSample.lerp(from, to, 0.25),
        const LightSample(r: 63.75, g: 87.5, b: 200, intensity: 0.875),
      );
    });

    test('scaled multiplies only the intensity', () {
      const sample = LightSample(r: 200, g: 100, b: 50, intensity: 0.8);
      expect(
        sample.scaled(0.5),
        const LightSample(r: 200, g: 100, b: 50, intensity: 0.4),
      );
      expect(sample.scaled(1), sample);
      expect(sample.scaled(0).intensity, 0);
    });

    test('boosted raises the intensity by a ratio, up to 1', () {
      const sample = LightSample(r: 10, g: 20, b: 30, intensity: 0.5);
      expect(
        sample.boosted(0.4),
        const LightSample(r: 10, g: 20, b: 30, intensity: 0.7),
      );
      expect(sample.boosted(0), sample);
      expect(
        const LightSample(r: 10, g: 20, b: 30, intensity: 0.9).boosted(0.4),
        const LightSample(r: 10, g: 20, b: 30, intensity: 1),
      );
    });
  });
}
