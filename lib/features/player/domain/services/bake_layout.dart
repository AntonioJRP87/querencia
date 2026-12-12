import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';

/// A frame of a baked clip: where it is in the baked atlas and where it was
/// in the common canvas of the layers.
class BakedFrame extends Equatable {
  /// Creates the frame.
  const BakedFrame({
    required this.index,
    required this.rect,
    required this.origin,
    required this.pivotTrimmed,
    required this.empty,
  });

  /// The index of the frame in the clip.
  final int index;

  /// Where it is in the baked atlas; of size 0 if it is empty.
  final PixelRect rect;

  /// Where its top-left corner is in the canvas of the layers.
  final PixelPoint origin;

  /// The pivot, in the coordinates of the baked frame: the pivot of the
  /// canvas, the same for every layer.
  final PixelPoint pivotTrimmed;

  /// Whether no layer has anything to draw in the frame.
  final bool empty;

  @override
  List<Object?> get props => [index, rect, origin, pivotTrimmed, empty];
}

/// Where each frame of a clip goes in its baked atlas, and the size of it.
class BakedClipLayout extends Equatable {
  /// Creates the layout.
  const BakedClipLayout({
    required this.width,
    required this.height,
    required this.frames,
  });

  /// Width of the baked atlas.
  final int width;

  /// Height of the baked atlas.
  final int height;

  /// The frames, in the order of the clip.
  final List<BakedFrame> frames;

  /// Where the top-left corner of [layer] goes in the baked atlas when it is
  /// drawn into [frame]: the same place it had in the canvas.
  PixelPoint destinationOf(BakedFrame frame, SpriteFrame layer) => PixelPoint(
    frame.rect.x + layer.offset.x - frame.origin.x,
    frame.rect.y + layer.offset.y - frame.origin.y,
  );

  @override
  List<Object?> get props => [width, height, frames];
}

/// Lays out the baked atlas of a clip of the player (spec 010, plan D-1).
///
/// Each baked frame is the box that holds all the layers of that frame in the
/// common canvas; the frames are put in rows, left to right, with [margin]
/// pixels around each one, in one atlas of at most [maxSize] × [maxSize].
class BakeLayout {
  /// Creates the layout with the size of an atlas and the margin.
  const BakeLayout({required this.maxSize, required this.margin});

  /// The biggest side of an atlas, in pixels.
  final int maxSize;

  /// The pixels left around each frame.
  final int margin;

  /// The layout of a clip whose frame `i` has the layers `frames[i]` (in any
  /// order; empty layers are allowed), or a [ClipTooBigFailure] if it does
  /// not fit in one atlas.
  Either<ClipTooBigFailure, BakedClipLayout> layout(
    List<List<SpriteFrame>> frames,
  ) {
    final placed = <BakedFrame>[];
    var x = margin;
    var y = margin;
    var rowHeight = 0;
    var right = 0;
    var bottom = 0;
    for (var i = 0; i < frames.length; i++) {
      final layers = frames[i].where((f) => !f.empty).toList();
      if (layers.isEmpty) {
        placed.add(
          BakedFrame(
            index: i,
            rect: const PixelRect(x: 0, y: 0, width: 0, height: 0),
            origin: const PixelPoint(0, 0),
            pivotTrimmed: const PixelPoint(0, 0),
            empty: true,
          ),
        );
        continue;
      }
      final left = layers.map((f) => f.offset.x).reduce(math.min).floor();
      final top = layers.map((f) => f.offset.y).reduce(math.min).floor();
      final width =
          layers.map((f) => f.offset.x + f.rect.width).reduce(math.max).ceil() -
          left;
      final height =
          layers
              .map((f) => f.offset.y + f.rect.height)
              .reduce(math.max)
              .ceil() -
          top;
      if (width + 2 * margin > maxSize || height + 2 * margin > maxSize) {
        return _tooBig(width, height);
      }
      if (x + width + margin > maxSize) {
        x = margin;
        y += rowHeight + margin;
        rowHeight = 0;
      }
      final first = layers.first;
      placed.add(
        BakedFrame(
          index: i,
          rect: PixelRect(x: x, y: y, width: width, height: height),
          origin: PixelPoint(left.toDouble(), top.toDouble()),
          pivotTrimmed: PixelPoint(
            first.offset.x + first.pivotTrimmed.x - left,
            first.offset.y + first.pivotTrimmed.y - top,
          ),
          empty: false,
        ),
      );
      right = math.max(right, x + width + margin);
      bottom = math.max(bottom, y + height + margin);
      rowHeight = math.max(rowHeight, height);
      x += width + margin;
    }
    if (bottom > maxSize) return _tooBig(right, bottom);
    return Either.right(
      BakedClipLayout(width: right, height: bottom, frames: placed),
    );
  }

  Either<ClipTooBigFailure, BakedClipLayout> _tooBig(int width, int height) =>
      Either.left(ClipTooBigFailure(width, height, maxSize));
}
