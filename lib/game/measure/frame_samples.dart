import 'package:equatable/equatable.dart';

/// The mean, the p95 and the maximum of a series of measures in milliseconds
/// (spec 008, RF-25).
///
/// The p95 is the nearest rank: the smallest sample such that at least 95 % of
/// the samples are not above it. Samples that are not finite numbers are left
/// out, so one bad reading cannot ruin a whole capture.
class MetricSummary extends Equatable {
  /// Creates the summary from its values.
  const MetricSummary({
    required this.count,
    required this.mean,
    required this.p95,
    required this.max,
  });

  /// Summarises [samples], in milliseconds.
  factory MetricSummary.of(List<double> samples) {
    final sorted = samples.where((value) => value.isFinite).toList()..sort();
    if (sorted.isEmpty) return empty;
    final sum = sorted.fold<double>(0, (total, value) => total + value);
    final rank = (sorted.length * 0.95).ceil();
    return MetricSummary(
      count: sorted.length,
      mean: sum / sorted.length,
      p95: sorted[rank - 1],
      max: sorted.last,
    );
  }

  /// The summary of no samples.
  static const MetricSummary empty = MetricSummary(
    count: 0,
    mean: 0,
    p95: 0,
    max: 0,
  );

  /// How many samples there are.
  final int count;

  /// The mean, in milliseconds.
  final double mean;

  /// The p95, in milliseconds.
  final double p95;

  /// The slowest sample, in milliseconds.
  final double max;

  @override
  List<Object?> get props => [count, mean, p95, max];
}
