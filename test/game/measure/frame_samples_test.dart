import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/game/measure/frame_samples.dart';

void main() {
  group('MetricSummary.of', () {
    test('no samples is an empty summary, not an error', () {
      final summary = MetricSummary.of(const []);

      expect(summary.count, 0);
      expect(summary.mean, 0);
      expect(summary.p95, 0);
      expect(summary.max, 0);
      expect(summary, MetricSummary.empty);
    });

    test('one sample is its own mean, p95 and maximum', () {
      final summary = MetricSummary.of(const [7.5]);

      expect(summary.count, 1);
      expect(summary.mean, 7.5);
      expect(summary.p95, 7.5);
      expect(summary.max, 7.5);
    });

    test('the mean is the sum over the count', () {
      expect(MetricSummary.of(const [2, 4, 6, 8]).mean, 5);
    });

    test('the p95 is the value below which 95 % of the samples are', () {
      final samples = [for (var i = 1; i <= 100; i++) i.toDouble()];

      expect(MetricSummary.of(samples).p95, 95);
    });

    test('the p95 of 20 samples is the 19th (nearest rank)', () {
      final samples = [for (var i = 1; i <= 20; i++) i.toDouble()];

      expect(MetricSummary.of(samples).p95, 19);
    });

    test('a slow frame among many does not move the p95 but shows in the '
        'maximum', () {
      final samples = <double>[...List<double>.filled(99, 10), 90];

      final summary = MetricSummary.of(samples);

      expect(summary.p95, 10);
      expect(summary.max, 90);
    });

    test('the order of the samples does not matter', () {
      final summary = MetricSummary.of(const [9.0, 1.0, 5.0, 3.0, 7.0]);

      expect(summary.max, 9);
      expect(summary.p95, 9);
      expect(summary.mean, 5);
    });

    test('the list that was given is not changed', () {
      final samples = [3.0, 1.0, 2.0];

      MetricSummary.of(samples);

      expect(samples, [3.0, 1.0, 2.0]);
    });

    test('samples that are not numbers are left out', () {
      final summary = MetricSummary.of(const [
        1,
        double.nan,
        3,
        double.infinity,
      ]);

      expect(summary.count, 2);
      expect(summary.mean, 2);
    });
  });
}
