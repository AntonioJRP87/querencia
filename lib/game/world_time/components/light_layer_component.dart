import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/features/world_time/domain/entities/light_sample.dart';

/// The light of the world: a rectangle over the whole view that multiplies
/// what is under it by colour × intensity (spec 009, RF-12, RF-15, RF-31,
/// RF-37, plan D-5).
///
/// It goes in the viewport, under the interface, so the buttons and the
/// joystick are not tinted. It reads `light` at every frame: the light of
/// the controller, with the fade back and the flash already applied.
class LightLayerComponent extends PositionComponent {
  /// Creates the layer, which reads the light to draw from `light`.
  LightLayerComponent({required this._light});

  final LightSample Function() _light;
  final Paint _paint = Paint()..blendMode = BlendMode.multiply;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }

  @override
  void render(Canvas canvas) {
    final light = _light();
    final r = _channel(light.r, light.intensity);
    final g = _channel(light.g, light.intensity);
    final b = _channel(light.b, light.intensity);
    // Multiplying by white leaves the world as it is.
    if (r == 255 && g == 255 && b == 255) return;
    _paint.color = Color.fromARGB(255, r, g, b);
    canvas.drawRect(size.toRect(), _paint);
  }

  static int _channel(double value, double intensity) =>
      (value * intensity).round().clamp(0, 255);
}
