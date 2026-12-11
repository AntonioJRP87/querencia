import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// Flakes of snow over the whole view, falling and swaying (spec 009,
/// RF-32, RF-35, RF-36).
///
/// It keeps a fixed set of `capacity` flakes, placed with the injected
/// [Random] and moved back to the top when they leave at the bottom. It
/// draws the first `flakes().count` of them, all in a single
/// `drawRawPoints`, with the speed, the sway, the colour and the opacity of
/// `flakes()`. They do not move while `paused()` (RF-38).
class SnowEffectComponent extends PositionComponent {
  /// Creates the snow.
  SnowEffectComponent({
    required this._flakes,
    required int capacity,
    required this._paused,
    required this._random,
  }) : _x = Float64List(capacity),
       _y = Float64List(capacity),
       _phase = Float64List(capacity),
       _points = Float32List(capacity * 2);

  /// Size of a flake, in dp.
  static const double flakeDp = 3;

  /// Swings of a flake from side to side in a second.
  static const double swaysPerSecond = 0.5;

  final SnowEffect Function() _flakes;
  final bool Function() _paused;
  final Random _random;
  final Float64List _x;
  final Float64List _y;
  final Float64List _phase;
  final Float32List _points;
  final Paint _paint = Paint()
    ..strokeWidth = flakeDp
    ..strokeCap = StrokeCap.round;
  bool _placed = false;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    final old = this.size.clone();
    this.size = size;
    if (!_placed) {
      _placeAll();
    } else if (old.x > 0 && old.y > 0) {
      for (var i = 0; i < _x.length; i++) {
        _x[i] = _x[i] * size.x / old.x;
        _y[i] = _y[i] * size.y / old.y;
      }
    }
  }

  @override
  void update(double dt) {
    if (_paused() || !_placed) return;
    final fall = _flakes().speedDp * dt;
    final turn = 2 * pi * swaysPerSecond * dt;
    for (var i = 0; i < _x.length; i++) {
      _y[i] += fall;
      _phase[i] += turn;
      if (_y[i] > size.y + flakeDp) {
        _y[i] = -flakeDp;
        _x[i] = _random.nextDouble() * size.x;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final flakes = _flakes();
    final count = min(flakes.count, _x.length);
    if (count <= 0 || flakes.opacity <= 0 || !_placed) return;
    for (var i = 0; i < count; i++) {
      _points[i * 2] = _x[i] + flakes.swayDp * sin(_phase[i]);
      _points[i * 2 + 1] = _y[i];
    }
    _paint.color = Color(
      0xFF000000 | flakes.rgb,
    ).withValues(alpha: flakes.opacity.clamp(0, 1));
    canvas.drawRawPoints(
      PointMode.points,
      Float32List.sublistView(_points, 0, count * 2),
      _paint,
    );
  }

  /// Places every flake at random over the view, each at its own point of
  /// its sway.
  void _placeAll() {
    if (size.x <= 0 || size.y <= 0) return;
    for (var i = 0; i < _x.length; i++) {
      _x[i] = _random.nextDouble() * size.x;
      _y[i] = _random.nextDouble() * size.y;
      _phase[i] = _random.nextDouble() * 2 * pi;
    }
    _placed = true;
  }
}
