import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/animal_art/domain/services/frame_clock.dart';
import 'package:querencia/game/art/atlas_loader.dart';

/// How many logical pixels one pixel of a sprite takes: the sprites are
/// rendered at twice the size they are shown at (spec 008, RF-2).
const double logicalPixelsPerSpritePixel = 0.5;

/// How far a screen coordinate [screen] (in logical pixels) must move to land
/// on a whole physical pixel of a screen with [devicePixelRatio] physical
/// pixels per logical one.
double snapToPixel(double screen, double devicePixelRatio) {
  final physical = screen * devicePixelRatio;
  return (physical.roundToDouble() - physical) / devicePixelRatio;
}

/// The frame of an animal on the screen: the body of the animal as the atlas
/// of its model has it (spec 008, RF-2, RF-3, RF-5).
///
/// The position of the component is the point of the ground the animal stands
/// on: the pivot of each frame goes there. The frame is drawn from the atlas
/// without cutting or scaling it any more than the half that RF-2 says, with
/// a bilinear filter, and moved to a whole physical pixel so that it does not
/// shake. It does not decide what the animal does: the actor tells it the
/// animation, the direction and the speed with [pose].
class AnimalSpriteComponent extends PositionComponent {
  /// Creates the sprite of the model described by its sheet, drawn from the
  /// images that the atlas loader has loaded.
  AnimalSpriteComponent({
    required this._sheet,
    required this._atlases,
    this.devicePixelRatio = 1,
  }) : _clock = FrameClock(fps: _sheet.fps);

  /// Physical pixels per logical pixel of the screen it is drawn on.
  double devicePixelRatio;

  /// Whether the animation is held: nothing advances while it is true.
  bool paused = false;

  final SpriteSheet _sheet;
  final AtlasLoader _atlases;
  final FrameClock _clock;
  final Paint _paint = Paint()..filterQuality = FilterQuality.low;

  String _animation = 'idle';
  AnimalFacing _facing = AnimalFacing.s;
  double _playback = 1;

  /// Name of the animation that plays.
  String get animation => _animation;

  /// The direction the animal faces.
  AnimalFacing get facing => _facing;

  /// The frame that is drawn now.
  SpriteFrame get currentFrame => _frames(_animation, _facing)[_clock.frame];

  /// Sets what the animal does: [animation] facing [facing] at [playback]
  /// times the normal speed. A different animation starts from its first
  /// frame; turning keeps the frame it is on.
  ///
  /// Throws a [StateError] if the sheet has no such animation or direction.
  void pose({
    required String animation,
    required AnimalFacing facing,
    double playback = 1,
  }) {
    _frames(animation, facing);
    if (animation != _animation) _clock.reset();
    _animation = animation;
    _facing = facing;
    _playback = playback;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (paused) return;
    _clock.advance(
      Duration(microseconds: (dt * Duration.microsecondsPerSecond).round()),
      frameCount: _frames(_animation, _facing).length,
      playback: _playback,
    );
  }

  @override
  void render(Canvas canvas) {
    final frame = currentFrame;
    final atlas = _atlases.image(_fileOf(frame.atlas));
    final rect = frame.rect;
    final source = Rect.fromLTWH(
      rect.x.toDouble(),
      rect.y.toDouble(),
      rect.width.toDouble(),
      rect.height.toDouble(),
    );
    const scale = logicalPixelsPerSpritePixel;
    final left = -frame.pivotTrimmed.x * scale;
    final top = -frame.pivotTrimmed.y * scale;

    // Where the corner of the frame lands on the screen, to move it to a
    // whole physical pixel.
    final matrix = canvas.getTransform();
    final screenX = matrix[0] * left + matrix[12];
    final screenY = matrix[5] * top + matrix[13];
    final dx = matrix[0] == 0
        ? 0.0
        : snapToPixel(screenX, devicePixelRatio) / matrix[0];
    final dy = matrix[5] == 0
        ? 0.0
        : snapToPixel(screenY, devicePixelRatio) / matrix[5];

    canvas.drawImageRect(
      atlas,
      source,
      Rect.fromLTWH(
        left + dx,
        top + dy,
        rect.width * scale,
        rect.height * scale,
      ),
      _paint,
    );
  }

  /// The frame in one colour, moved [outset] to every side: what is left
  /// showing behind the sprite is a line of that width round it.
  void paintSilhouette(
    Canvas canvas, {
    required double outset,
    required Color color,
  }) {
    final frame = currentFrame;
    final atlas = _atlases.image(_fileOf(frame.atlas));
    final rect = frame.rect;
    final source = Rect.fromLTWH(
      rect.x.toDouble(),
      rect.y.toDouble(),
      rect.width.toDouble(),
      rect.height.toDouble(),
    );
    const scale = logicalPixelsPerSpritePixel;
    final paint = Paint()
      ..filterQuality = FilterQuality.low
      ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn);
    for (var i = 0; i < _silhouetteDirections; i++) {
      final angle = 2 * math.pi * i / _silhouetteDirections;
      canvas.drawImageRect(
        atlas,
        source,
        Rect.fromLTWH(
          -frame.pivotTrimmed.x * scale + outset * math.cos(angle),
          -frame.pivotTrimmed.y * scale + outset * math.sin(angle),
          rect.width * scale,
          rect.height * scale,
        ),
        paint,
      );
    }
  }

  static const int _silhouetteDirections = 16;

  List<SpriteFrame> _frames(String animation, AnimalFacing facing) {
    final found = _sheet.animations[animation]?.frames[facing.name];
    if (found == null || found.isEmpty) {
      throw StateError(
        'The model ${_sheet.model} has no frames of $animation '
        'facing ${facing.name}.',
      );
    }
    return found;
  }

  String _fileOf(String atlasName) {
    for (final atlas in _sheet.atlases) {
      if (atlas.name == atlasName) return atlas.file;
    }
    throw StateError(
      'The model ${_sheet.model} has no atlas called $atlasName.',
    );
  }
}
