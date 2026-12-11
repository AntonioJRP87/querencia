import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';

/// Drops of rain over the whole view (spec 009, RF-30, RF-31, RF-35,
/// RF-36). One is made for the rain and another for the storm, so while one
/// weather fades into the other both are seen, each with its share.
///
/// It keeps a fixed set of `capacity` drops, placed with the injected
/// [Random] and moved back to the top when they leave at the bottom. It
/// draws the first `drops().count` of them, all in a single
/// `drawRawPoints`, with the speed, the slant, the colour and the opacity
/// of `drops()`. They do not move while `paused()` (RF-38).
class RainEffectComponent extends PositionComponent {
  /// Creates the rain.
  RainEffectComponent({
    required this._drops,
    required int capacity,
    required this._paused,
    required this._random,
  }) : _x = Float64List(capacity),
       _y = Float64List(capacity),
       _points = Float32List(capacity * 4);

  /// Length of a drop: the way it falls in one frame at 60 fps, so it looks
  /// like the blur of its movement.
  static const double streakSeconds = 1 / 60;

  /// Width of the line of a drop, in dp.
  static const double strokeWidthDp = 1;

  final RainEffect Function() _drops;
  final bool Function() _paused;
  final Random _random;
  final Float64List _x;
  final Float64List _y;
  final Float32List _points;
  final Paint _paint = Paint()
    ..strokeWidth = strokeWidthDp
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
    final drops = _drops();
    final angle = drops.angleDegrees * pi / 180;
    final dx = sin(angle) * drops.speedDp * dt;
    final dy = cos(angle) * drops.speedDp * dt;
    final length = drops.speedDp * streakSeconds;
    for (var i = 0; i < _x.length; i++) {
      _x[i] += dx;
      _y[i] += dy;
      if (_y[i] - cos(angle) * length > size.y) {
        _y[i] = -_random.nextDouble() * length;
        _x[i] = _startX(angle);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final drops = _drops();
    final count = min(drops.count, _x.length);
    if (count <= 0 || drops.opacity <= 0 || !_placed) return;
    final angle = drops.angleDegrees * pi / 180;
    final length = drops.speedDp * streakSeconds;
    final tailX = sin(angle) * length;
    final tailY = cos(angle) * length;
    for (var i = 0; i < count; i++) {
      final at = i * 4;
      _points[at] = _x[i];
      _points[at + 1] = _y[i];
      _points[at + 2] = _x[i] - tailX;
      _points[at + 3] = _y[i] - tailY;
    }
    _paint.color = Color(
      0xFF000000 | drops.rgb,
    ).withValues(alpha: drops.opacity.clamp(0, 1));
    canvas.drawRawPoints(
      PointMode.lines,
      Float32List.sublistView(_points, 0, count * 4),
      _paint,
    );
  }

  /// Places every drop at random over the view.
  void _placeAll() {
    if (size.x <= 0 || size.y <= 0) return;
    final angle = _drops().angleDegrees * pi / 180;
    for (var i = 0; i < _x.length; i++) {
      _x[i] = _startX(angle);
      _y[i] = _random.nextDouble() * size.y;
    }
    _placed = true;
  }

  /// Where a drop starts across: also to the left of the view, so the
  /// slanted drops cover its left side as they fall.
  double _startX(double angle) {
    final left = -tan(angle) * size.y;
    return left + _random.nextDouble() * (size.x - left);
  }
}
