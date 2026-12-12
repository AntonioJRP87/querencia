import 'package:querencia/features/player/domain/entities/player_catalog.dart';

/// The colour of a ramp at a luminance (spec 010, RF-14).
///
/// The colours of the ramp are evenly spaced from black (0) to white (1) and
/// the colour between two of them is the straight mix of both. This is the
/// rule the shader of the game and the review sheets of the export follow too;
/// the test with the vector shared with Python keeps the three the same.
class RampSampler {
  /// Creates the service.
  const RampSampler();

  /// The colour of [ramp] at [luminance], from 0 to 1 (outside, it is
  /// clamped), with each channel from 0 to 255 and not rounded.
  ({double r, double g, double b}) colorAt(double luminance, ColorRamp ramp) {
    final colors = ramp.colors;
    final l = luminance.clamp(0.0, 1.0);
    final x = l * (colors.length - 1);
    final i = x.floor().clamp(0, colors.length - 2);
    final t = x - i;
    final from = colors[i];
    final to = colors[i + 1];
    double mix(int a, int b) => a + (b - a) * t;
    return (r: mix(from.r, to.r), g: mix(from.g, to.g), b: mix(from.b, to.b));
  }
}
