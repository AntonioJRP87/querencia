import 'package:equatable/equatable.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// The light at one instant: a colour, each component from 0 to 255 with
/// fractions, and an intensity from 0 to 1.
///
/// The components are not rounded, so that a slow transition changes the
/// light a little every frame (spec 009, RF-14).
class LightSample extends Equatable {
  /// Creates the sample.
  const LightSample({
    required this.r,
    required this.g,
    required this.b,
    required this.intensity,
  });

  /// The sample of a point of reference of the light.
  factory LightSample.of(LightPoint point) => LightSample(
    r: ((point.rgb >> 16) & 0xFF).toDouble(),
    g: ((point.rgb >> 8) & 0xFF).toDouble(),
    b: (point.rgb & 0xFF).toDouble(),
    intensity: point.intensity,
  );

  /// The light at [t] (from 0 to 1) of the way from [from] to [to]: each
  /// component of the colour and the intensity, on its own (RF-13).
  factory LightSample.lerp(LightSample from, LightSample to, double t) =>
      LightSample(
        r: _lerp(from.r, to.r, t),
        g: _lerp(from.g, to.g, t),
        b: _lerp(from.b, to.b, t),
        intensity: _lerp(from.intensity, to.intensity, t),
      );

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  /// Red, from 0 to 255.
  final double r;

  /// Green, from 0 to 255.
  final double g;

  /// Blue, from 0 to 255.
  final double b;

  /// Intensity, from 0 (black) to 1 (the neutral light of the render).
  final double intensity;

  /// The same colour with the intensity multiplied by [factor] (the factor
  /// of the weather, RF-15).
  LightSample scaled(double factor) =>
      LightSample(r: r, g: g, b: b, intensity: intensity * factor);

  /// The same colour with the intensity raised by [ratio] (0.4 = +40 %, the
  /// flash of a storm), never above 1.
  LightSample boosted(double ratio) => LightSample(
    r: r,
    g: g,
    b: b,
    intensity: (intensity * (1 + ratio)).clamp(0, 1).toDouble(),
  );

  @override
  List<Object?> get props => [r, g, b, intensity];
}
