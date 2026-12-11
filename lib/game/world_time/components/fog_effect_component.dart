import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// The fog: a veil over the whole view that lowers the contrast of the
/// world, and two soft bands that drift across it (spec 009, RF-33, RF-35,
/// RF-36).
///
/// It reads the fog to draw from `fog` at every frame (the one of the data
/// times its share of the weather, from the controller), so it fades in and
/// out with the weather. The bands do not move while `paused` (RF-38).
class FogEffectComponent extends PositionComponent {
  /// Creates the fog.
  FogEffectComponent({required this._fog, required this._paused});

  /// Where each band starts and how tall it is, as fractions of the height
  /// of the view.
  static const List<({double top, double height})> _bands = [
    (top: 0.15, height: 0.3),
    (top: 0.55, height: 0.3),
  ];

  final FogEffect Function() _fog;
  final bool Function() _paused;
  final Paint _veil = Paint();
  final Paint _band = Paint();
  double _offset = 0;

  /// How far the bands have moved, in dp, from 0 to the width of the view.
  double get bandOffset => _offset;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }

  @override
  void update(double dt) {
    if (_paused() || size.x <= 0) return;
    _offset = (_offset + _fog().bandSpeedDp * dt) % size.x;
  }

  @override
  void render(Canvas canvas) {
    final fog = _fog();
    if (fog.opacity <= 0 && fog.bandOpacity <= 0) return;
    final color = Color(0xFF000000 | fog.rgb);

    _veil.color = color.withValues(alpha: fog.opacity.clamp(0, 1));
    canvas.drawRect(size.toRect(), _veil);

    final bandColor = color.withValues(alpha: fog.bandOpacity.clamp(0, 1));
    final clear = color.withValues(alpha: 0);
    for (final (index, band) in _bands.indexed) {
      // The second band goes the other way round, so they do not move as one.
      final start = index.isEven ? _offset : size.x - _offset;
      _band.shader = Gradient.linear(
        Offset(start, 0),
        Offset(start + size.x, 0),
        [clear, bandColor, clear],
        const [0, 0.5, 1],
        TileMode.repeated,
      );
      canvas.drawRect(
        Rect.fromLTWH(0, size.y * band.top, size.x, size.y * band.height),
        _band,
      );
    }
  }
}
