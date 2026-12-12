import 'package:equatable/equatable.dart';

/// A point or size in whole pixels of an atlas or of the canvas.
class PixelPoint extends Equatable {
  /// Creates the point.
  const PixelPoint(this.x, this.y);

  /// Pixels to the right.
  final double x;

  /// Pixels down.
  final double y;

  @override
  List<Object?> get props => [x, y];
}

/// Where a frame is in its atlas, in pixels.
class PixelRect extends Equatable {
  /// Creates the rectangle.
  const PixelRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  /// Left edge.
  final int x;

  /// Top edge.
  final int y;

  /// Width.
  final int width;

  /// Height.
  final int height;

  @override
  List<Object?> get props => [x, y, width, height];
}

/// One frame of an animation, as the JSON of the export describes it.
///
/// The layers of the player (spec 010) add two things that the animals do
/// not have: the [depth] of the layer in that frame, to order the layers, and
/// [empty] frames, where the layer cannot be seen (the features from behind).
class SpriteFrame extends Equatable {
  /// Creates the frame.
  const SpriteFrame({
    required this.name,
    required this.atlas,
    required this.rect,
    required this.offset,
    required this.pivotTrimmed,
    this.depth,
  }) : empty = false;

  /// A frame where the layer cannot be seen: it has no pixels in any atlas.
  const SpriteFrame.empty({required this.name, this.depth})
    : atlas = '',
      rect = const PixelRect(x: 0, y: 0, width: 0, height: 0),
      offset = const PixelPoint(0, 0),
      pivotTrimmed = const PixelPoint(0, 0),
      empty = true;

  /// Name of the frame (`<model>_<animation>_<direction>_<NNN>`).
  final String name;

  /// Name of the atlas that has it.
  final String atlas;

  /// Where it is in the atlas.
  final PixelRect rect;

  /// Where its top-left corner was in the canvas.
  final PixelPoint offset;

  /// The pivot, on the ground, in the coordinates of the trimmed frame.
  final PixelPoint pivotTrimmed;

  /// How far the layer is from the camera in this frame, in tiles; `null`
  /// when the model does not say (the animals).
  final double? depth;

  /// Whether the frame has nothing to draw.
  final bool empty;

  @override
  List<Object?> get props => [
    name,
    atlas,
    rect,
    offset,
    pivotTrimmed,
    depth,
    empty,
  ];
}

/// An animation: the frames of each direction.
class SpriteAnimation extends Equatable {
  /// Creates the animation.
  const SpriteAnimation({
    required this.name,
    required this.loop,
    required this.frames,
  });

  /// Name (`idle`, `walk`, ...).
  final String name;

  /// Whether it plays in a loop.
  final bool loop;

  /// The frames of each direction, by name of direction (`s`, `sw`, ...).
  final Map<String, List<SpriteFrame>> frames;

  /// How many frames each direction has.
  int get frameCount => frames.values.isEmpty ? 0 : frames.values.first.length;

  @override
  List<Object?> get props => [name, loop, frames];
}

/// An image of the atlas: its name, its file and its size.
class SpriteAtlasRef extends Equatable {
  /// Creates the reference.
  const SpriteAtlasRef({
    required this.name,
    required this.file,
    required this.width,
    required this.height,
  });

  /// Name of the atlas, as the frames name it.
  final String name;

  /// Name of its PNG file, next to the JSON.
  final String file;

  /// Width in pixels.
  final int width;

  /// Height in pixels.
  final int height;

  @override
  List<Object?> get props => [name, file, width, height];
}

/// What the JSON of an exported model says (format `1` of spec 006), for the
/// body of the animal. The shadow is drawn by the game, not read from here.
class SpriteSheet extends Equatable {
  /// Creates the sheet.
  const SpriteSheet({
    required this.model,
    required this.fps,
    required this.canvas,
    required this.directions,
    required this.atlases,
    required this.animations,
  });

  /// Name of the model.
  final String model;

  /// Frames per second of the animations.
  final int fps;

  /// Side of the square canvas the frames were rendered on, in pixels.
  final int canvas;

  /// The directions the model has, in the order of the JSON.
  final List<String> directions;

  /// The atlases of the body.
  final List<SpriteAtlasRef> atlases;

  /// The animations, by name.
  final Map<String, SpriteAnimation> animations;

  @override
  List<Object?> get props => [
    model,
    fps,
    canvas,
    directions,
    atlases,
    animations,
  ];
}
