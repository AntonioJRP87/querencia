import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/game/art/animal_sprite_component.dart';
import 'package:querencia/game/art/atlas_loader.dart';

import '../../support/png_atlas.dart';

const _atlasName = 'dog_body_00';
const _atlasFile = 'dog_body_00.png';

SpriteFrame _frame(String name, int x) => SpriteFrame(
  name: name,
  atlas: _atlasName,
  rect: PixelRect(x: x, y: 4, width: 20, height: 10),
  offset: const PixelPoint(100, 100),
  pivotTrimmed: const PixelPoint(10, 10),
);

SpriteSheet _sheet() => SpriteSheet(
  model: 'dog',
  fps: 12,
  canvas: 512,
  directions: [for (final f in AnimalFacing.values) f.name],
  atlases: const [
    SpriteAtlasRef(name: _atlasName, file: _atlasFile, width: 80, height: 20),
  ],
  animations: {
    'idle': SpriteAnimation(
      name: 'idle',
      loop: true,
      frames: {
        for (final f in AnimalFacing.values)
          f.name: [
            _frame('idle_${f.name}_0', 10),
            _frame('idle_${f.name}_1', 40),
          ],
      },
    ),
    'walk': SpriteAnimation(
      name: 'walk',
      loop: true,
      frames: {
        for (final f in AnimalFacing.values)
          f.name: [
            _frame('walk_${f.name}_0', 10),
            _frame('walk_${f.name}_1', 40),
            _frame('walk_${f.name}_2', 10),
            _frame('walk_${f.name}_3', 40),
          ],
      },
    ),
  },
);

Duration _frames(int n) =>
    Duration(microseconds: (n * 1e6 / 12).round() + 1000);

void main() {
  late AtlasLoader atlases;

  setUp(() => atlases = AtlasLoader());
  tearDown(() => atlases.dispose());

  Future<AnimalSpriteComponent> build(WidgetTester tester) async {
    await tester.runAsync(() async {
      await atlases.load({
        _atlasFile: await makePng(
          80,
          20,
          fills: [
            (
              rect: const ui.Rect.fromLTWH(10, 4, 20, 10),
              color: const ui.Color(0xFFD9B24A),
            ),
            (
              rect: const ui.Rect.fromLTWH(40, 4, 20, 10),
              color: const ui.Color(0xFFD9B24A),
            ),
          ],
        ),
      });
    });
    return AnimalSpriteComponent(
      sheet: _sheet(),
      atlases: atlases,
    );
  }

  group('the frame', () {
    testWidgets('starts on the first frame of idle facing south', (
      tester,
    ) async {
      final sprite = await build(tester);

      expect(sprite.animation, 'idle');
      expect(sprite.facing, AnimalFacing.s);
      expect(sprite.currentFrame.name, 'idle_s_0');
    });

    testWidgets('advances at 12 frames per second', (tester) async {
      final sprite = await build(tester)
        ..pose(animation: 'walk', facing: AnimalFacing.e)
        ..update(0.1);

      // 0.1 s = 1.2 frames.
      expect(sprite.currentFrame.name, 'walk_e_1');
    });

    testWidgets('loops after the last frame', (tester) async {
      final sprite = await build(tester)
        ..pose(animation: 'walk', facing: AnimalFacing.e)
        ..update(_frames(4).inMicroseconds / 1e6);

      expect(sprite.currentFrame.name, 'walk_e_0');
    });

    testWidgets('plays faster or slower by the playback', (tester) async {
      final sprite = await build(tester)
        ..pose(animation: 'walk', facing: AnimalFacing.e, playback: 2)
        ..update(0.1);

      // 0.1 s at double speed = 2.4 frames.
      expect(sprite.currentFrame.name, 'walk_e_2');
    });

    testWidgets('many small steps add up to one big one', (tester) async {
      final sprite = await build(tester)
        ..pose(animation: 'walk', facing: AnimalFacing.e);
      for (var i = 0; i < 10; i++) {
        sprite.update(0.01);
      }

      expect(sprite.currentFrame.name, 'walk_e_1');
    });

    testWidgets('a new animation starts from its first frame', (tester) async {
      final sprite = await build(tester)
        ..pose(animation: 'walk', facing: AnimalFacing.e)
        ..update(0.2)
        ..pose(animation: 'idle', facing: AnimalFacing.e);

      expect(sprite.currentFrame.name, 'idle_e_0');
    });

    testWidgets('turning keeps the frame it was on', (tester) async {
      final sprite = await build(tester)
        ..pose(animation: 'walk', facing: AnimalFacing.e)
        ..update(0.1)
        ..pose(animation: 'walk', facing: AnimalFacing.ne);

      expect(sprite.currentFrame.name, 'walk_ne_1');
    });

    testWidgets('a paused sprite does not advance', (tester) async {
      final sprite = await build(tester)
        ..pose(animation: 'walk', facing: AnimalFacing.e)
        ..paused = true
        ..update(1);

      expect(sprite.currentFrame.name, 'walk_e_0');

      sprite
        ..paused = false
        ..update(0.1);

      expect(sprite.currentFrame.name, 'walk_e_1');
    });

    testWidgets('an animation that the sheet does not have is a state error', (
      tester,
    ) async {
      final sprite = await build(tester);

      expect(
        () => sprite.pose(animation: 'fly', facing: AnimalFacing.s),
        throwsStateError,
      );
    });
  });

  group('the drawing', () {
    // The frame is 20 x 10 px of atlas: 10 x 5 logical px. Its pivot is at
    // (10, 10) px of the frame: (5, 5) logical, the bottom middle.
    const width = 40;
    const height = 30;

    Future<Uint8List> paint(
      WidgetTester tester,
      AnimalSpriteComponent sprite, {
      double dx = 0,
      double dy = 0,
    }) async {
      late Uint8List pixels;
      await tester.runAsync(() async {
        pixels = await paintPixels(width, height, (canvas) {
          canvas
            ..translate(dx, dy)
            ..translate(20, 20);
          sprite.render(canvas);
        });
      });
      return pixels;
    }

    testWidgets('draws the frame at half size with the pivot on the '
        'position', (tester) async {
      final pixels = await paint(tester, await build(tester));

      // Position (20, 20): the frame covers x 15..25 and y 15..20.
      expect(alphaAt(pixels, width, 15, 15), 255);
      expect(alphaAt(pixels, width, 24, 19), 255);
      expect(alphaAt(pixels, width, 14, 17), 0);
      expect(alphaAt(pixels, width, 25, 17), 0);
      expect(alphaAt(pixels, width, 20, 14), 0);
      expect(alphaAt(pixels, width, 20, 20), 0);
    });

    testWidgets('draws the frame it is on', (tester) async {
      final sprite = await build(tester)
        ..update(0.1); // idle, second frame: another place of the atlas

      final pixels = await paint(tester, sprite);

      expect(alphaAt(pixels, width, 20, 17), 255);
    });

    testWidgets('puts a position between pixels on a whole pixel', (
      tester,
    ) async {
      final pixels = await paint(
        tester,
        await build(tester),
        dx: 0.4,
        dy: 0.3,
      );

      // Without rounding the edges would be half transparent.
      for (var y = 0; y < height; y++) {
        for (var x = 0; x < width; x++) {
          final alpha = alphaAt(pixels, width, x, y);
          expect(alpha == 0 || alpha == 255, isTrue, reason: '($x, $y)');
        }
      }
    });
  });

  group('snapToPixel', () {
    test('moves a point to the nearest physical pixel', () {
      expect(snapToPixel(10.4, 1), closeTo(-0.4, 1e-9));
      expect(snapToPixel(10.6, 1), closeTo(0.4, 1e-9));
      expect(snapToPixel(10.3, 2), closeTo(0.2, 1e-9));
    });

    test('leaves a point that is on a pixel', () {
      expect(snapToPixel(12, 1), 0);
      expect(snapToPixel(12.5, 2), 0);
    });
  });
}
