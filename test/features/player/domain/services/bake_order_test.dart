import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/services/bake_layout.dart';
import 'package:querencia/features/player/domain/services/layer_order.dart';
import 'package:querencia/features/player/domain/services/resident_clips.dart';

/// The pivot of the common canvas of 1024 px, where every layer is drawn.
const _pivot = PixelPoint(512, 512);

/// A frame of a layer whose trimmed box starts at ([x], [y]) of the canvas
/// and measures [w] × [h], with the pivot of the canvas.
SpriteFrame _frame(
  double x,
  double y,
  int w,
  int h, {
  double? depth,
  String name = 'f',
}) => SpriteFrame(
  name: name,
  atlas: 'a',
  rect: PixelRect(x: 0, y: 0, width: w, height: h),
  offset: PixelPoint(x, y),
  pivotTrimmed: PixelPoint(_pivot.x - x, _pivot.y - y),
  depth: depth,
);

void main() {
  group('the order of the layers in a frame (RF-13)', () {
    const order = LayerOrder();

    test('the body first, and then from the furthest to the nearest', () {
      final result = order.orderFor({
        LayerKind.tool: _frame(0, 0, 1, 1, depth: 9.5),
        LayerKind.hair: _frame(0, 0, 1, 1, depth: 10.2),
        LayerKind.body: _frame(0, 0, 1, 1, depth: 9),
        LayerKind.outfit: _frame(0, 0, 1, 1, depth: 9.8),
        LayerKind.features: _frame(0, 0, 1, 1, depth: 9.1),
      });

      expect(result, [
        LayerKind.body,
        LayerKind.hair,
        LayerKind.outfit,
        LayerKind.tool,
        LayerKind.features,
      ]);
    });

    test('the body goes first even when it is the nearest', () {
      final result = order.orderFor({
        LayerKind.body: _frame(0, 0, 1, 1, depth: 1),
        LayerKind.tool: _frame(0, 0, 1, 1, depth: 50),
      });

      expect(result, [LayerKind.body, LayerKind.tool]);
    });

    test('the same depth goes by features, outfit, hair and tool', () {
      final result = order.orderFor({
        LayerKind.tool: _frame(0, 0, 1, 1, depth: 3),
        LayerKind.hair: _frame(0, 0, 1, 1, depth: 3),
        LayerKind.outfit: _frame(0, 0, 1, 1, depth: 3),
        LayerKind.features: _frame(0, 0, 1, 1, depth: 3),
      });

      expect(result, [
        LayerKind.features,
        LayerKind.outfit,
        LayerKind.hair,
        LayerKind.tool,
      ]);
    });

    test('without depth, the layers go in that same fixed order', () {
      final result = order.orderFor({
        LayerKind.hair: _frame(0, 0, 1, 1),
        LayerKind.body: _frame(0, 0, 1, 1),
        LayerKind.features: _frame(0, 0, 1, 1),
      });

      expect(result, [LayerKind.body, LayerKind.features, LayerKind.hair]);
    });

    test('an empty layer is left out, and a frame without body is fine', () {
      final result = order.orderFor({
        LayerKind.body: const SpriteFrame.empty(name: 'b'),
        LayerKind.features: const SpriteFrame.empty(name: 'f', depth: 1),
        LayerKind.outfit: _frame(0, 0, 1, 1, depth: 2),
      });

      expect(result, [LayerKind.outfit]);
      expect(order.orderFor({}), isEmpty);
    });
  });

  group('the layout of a baked clip', () {
    const layout = BakeLayout(maxSize: 2048, margin: 2);

    test('each frame is the box that holds all its layers', () {
      final result = layout.layout([
        [
          _frame(400, 300, 200, 400), // body
          _frame(380, 280, 100, 60), // hair, more to the left and up
          _frame(550, 500, 120, 40), // tool, more to the right
        ],
      ]);

      final clip = result.getRight().toNullable()!;
      final frame = clip.frames.single;
      expect(frame.origin, const PixelPoint(380, 280));
      expect(frame.rect.width, 670 - 380);
      expect(frame.rect.height, 700 - 280);
    });

    test('the pivot of each baked frame is the pivot of the canvas', () {
      final clip = layout
          .layout([
            [_frame(400, 300, 200, 400), _frame(380, 280, 100, 60)],
            [_frame(420, 310, 180, 390)],
          ])
          .getRight()
          .toNullable()!;

      for (final frame in clip.frames) {
        expect(frame.origin.x + frame.pivotTrimmed.x, _pivot.x);
        expect(frame.origin.y + frame.pivotTrimmed.y, _pivot.y);
      }
    });

    test('each layer is drawn where it was in the canvas', () {
      final hair = _frame(380, 280, 100, 60);
      final body = _frame(400, 300, 200, 400);
      final clip = layout
          .layout([
            [body, hair],
          ])
          .getRight()
          .toNullable()!;
      final frame = clip.frames.single;

      expect(
        clip.destinationOf(frame, hair),
        PixelPoint(frame.rect.x.toDouble(), frame.rect.y.toDouble()),
      );
      expect(
        clip.destinationOf(frame, body),
        PixelPoint(frame.rect.x + 20.0, frame.rect.y + 20.0),
      );
    });

    test('the frames do not overlap and keep the margin', () {
      final frames = [
        for (var i = 0; i < 12; i++)
          [_frame(400.0 + i, 300, 300 + i * 10, 420)],
      ];

      final clip = layout.layout(frames).getRight().toNullable()!;
      final rects = clip.frames.map((f) => f.rect).toList();

      for (final r in rects) {
        expect(r.x, greaterThanOrEqualTo(2));
        expect(r.y, greaterThanOrEqualTo(2));
        expect(r.x + r.width + 2, lessThanOrEqualTo(clip.width));
        expect(r.y + r.height + 2, lessThanOrEqualTo(clip.height));
      }
      for (var i = 0; i < rects.length; i++) {
        for (var j = i + 1; j < rects.length; j++) {
          final a = rects[i];
          final b = rects[j];
          final apart =
              a.x + a.width + 2 <= b.x ||
              b.x + b.width + 2 <= a.x ||
              a.y + a.height + 2 <= b.y ||
              b.y + b.height + 2 <= a.y;
          expect(apart, isTrue, reason: '$i and $j');
        }
      }
      expect(clip.width, lessThanOrEqualTo(2048));
      expect(clip.height, lessThanOrEqualTo(2048));
      expect(clip.frames.map((f) => f.index), List.generate(12, (i) => i));
    });

    test('a frame whose layers are all empty is an empty baked frame', () {
      final clip = layout
          .layout([
            [
              const SpriteFrame.empty(name: 'a'),
              const SpriteFrame.empty(name: 'b'),
            ],
            [_frame(400, 300, 10, 10)],
          ])
          .getRight()
          .toNullable()!;

      expect(clip.frames.first.empty, isTrue);
      expect(clip.frames.first.rect.width, 0);
      expect(clip.frames.last.empty, isFalse);
    });

    test('an empty layer does not widen the box', () {
      final clip = layout
          .layout([
            [_frame(400, 300, 10, 10), const SpriteFrame.empty(name: 'e')],
          ])
          .getRight()
          .toNullable()!;

      expect(clip.frames.single.origin, const PixelPoint(400, 300));
      expect(clip.frames.single.rect.width, 10);
    });

    test('a clip that does not fit in one atlas is a failure', () {
      final tooWide = layout.layout([
        [_frame(0, 0, 2046, 10)],
      ]);
      final tooMany = layout.layout([
        for (var i = 0; i < 30; i++) [_frame(0, 0, 1000, 400)],
      ]);

      expect(tooWide.getLeft().toNullable(), isA<ClipTooBigFailure>());
      expect(tooMany.getLeft().toNullable(), isA<ClipTooBigFailure>());
      expect(
        layout.layout([
          [_frame(0, 0, 2044, 10)],
        ]).isRight(),
        isTrue,
      );
    });
  });

  group('the clips always loaded (RF-21)', () {
    const resident = ResidentClips();

    test('rest, walk and run in the 8 directions: 24 clips', () {
      final clips = resident.clips(tired: false);

      expect(clips, hasLength(24));
      expect(clips.map((c) => c.$1).toSet(), {
        PlayerAnimation.idle,
        PlayerAnimation.walk,
        PlayerAnimation.run,
      });
      for (final animation in clips.map((c) => c.$1).toSet()) {
        expect(
          clips.where((c) => c.$1 == animation).map((c) => c.$2).toSet(),
          AnimalFacing.values.toSet(),
        );
      }
    });

    test(
      'without energy, walking without energy takes the place of walking',
      () {
        final clips = resident.clips(tired: true);

        expect(clips, hasLength(24));
        expect(clips.map((c) => c.$1).toSet(), {
          PlayerAnimation.idle,
          PlayerAnimation.walkTired,
          PlayerAnimation.run,
        });
      },
    );

    test('an animation asked for is not resident', () {
      expect(
        resident.isResident(PlayerAnimation.dig, tired: false),
        isFalse,
      );
      expect(
        resident.isResident(PlayerAnimation.sleep, tired: false),
        isFalse,
      );
      expect(resident.isResident(PlayerAnimation.walk, tired: false), isTrue);
      expect(resident.isResident(PlayerAnimation.walk, tired: true), isFalse);
      expect(
        resident.isResident(PlayerAnimation.walkTired, tired: true),
        isTrue,
      );
    });
  });
}
