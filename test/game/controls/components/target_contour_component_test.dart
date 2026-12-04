import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/game/controls/components/dog_test_component.dart';
import 'package:querencia/game/controls/components/target_contour_component.dart';
import 'package:querencia/game/map/components/map_object_component.dart';

void main() {
  const rules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
    cameraMarginTiles: 2,
    cameraMarginVerticalTiles: 2,
  );
  final projection = IsometricProjection.forStaggered(rules: rules);

  late Sprite sprite;

  setUpAll(() async {
    // An opaque red square: a transparent image would have no silhouette.
    final completer = Completer<Image>();
    decodeImageFromPixels(
      Uint8List.fromList(
        List.generate(8 * 8 * 4, (i) => i % 4 == 0 || i % 4 == 3 ? 255 : 0),
      ),
      8,
      8,
      PixelFormat.rgba8888,
      completer.complete,
    );
    sprite = Sprite(await completer.future);
  });

  MapObjectComponent objectAt(double x, double y, {int order = 1}) {
    final base = MapPoint(x: x, y: y);
    final screen = projection.toScreen(base);
    return MapObjectComponent(
      object: MapObject(id: order, name: 'casa', base: base, order: order),
      sprite: sprite,
      size: Vector2(100, 120),
      basePosition: screen,
    );
  }

  TargetContourComponent contour() => TargetContourComponent(
    contourDp: 2,
    blinkDuration: const Duration(milliseconds: 150),
  );

  void advance(TargetContourComponent c, int milliseconds) {
    for (var i = 0; i < milliseconds ~/ 10; i++) {
      c.update(0.01);
    }
  }

  test('is gold, 2 dp, and has no target at the start', () {
    final c = contour();
    expect(c.color, AppColors.gold);
    expect(c.strokeDp, 2);
    expect(c.target, isNull);
  });

  test('follow puts it on the target: place, size, anchor', () {
    final house = objectAt(10, 5);
    final c = contour()..follow(house);
    expect(c.target, same(house));
    expect(c.position, house.position);
    expect(c.size, house.size);
    expect(c.anchor, house.anchor);
  });

  test('only one: another target takes the previous one away at once', () {
    final a = objectAt(10, 5);
    final b = objectAt(12, 5, order: 2);
    final c = contour()
      ..follow(a)
      ..follow(b);
    expect(c.target, same(b));
    expect(c.position, b.position);
  });

  test('no target: no contour, in that same call', () {
    final c = contour()
      ..follow(objectAt(10, 5))
      ..follow(null);
    expect(c.target, isNull);
  });

  test('it follows the dog when the dog moves', () {
    final dog = DogTestComponent(
      base: const MapPoint(x: 10, y: 5),
      rules: rules,
      projection: projection,
      order: 49,
    );
    final c = contour()..follow(dog);
    dog.base = const MapPoint(x: 11, y: 6);
    c.update(0.016);
    expect(c.position, dog.position);
    expect(c.priority, dog.priority - 1);
  });

  group('depth', () {
    test('just behind its target', () {
      final house = objectAt(10, 5);
      final c = contour()..follow(house);
      expect(c.priority, house.priority - 1);
    });

    test(
      'behind an object nearer to the camera, in front of a farther one',
      () {
        final target = objectAt(10, 5);
        final nearer = objectAt(10, 6, order: 2);
        final farther = objectAt(10, 4, order: 3);
        final c = contour()..follow(target);
        expect(c.priority, lessThan(nearer.priority));
        expect(c.priority, greaterThan(farther.priority));
      },
    );
  });

  group('the blink', () {
    test('is 150 ms of a thicker line, and never hidden', () {
      final c = contour()
        ..follow(objectAt(10, 5))
        ..blink();
      expect(c.isBlinking, isTrue);
      expect(c.strokeDp, 4);
      advance(c, 140);
      expect(c.isBlinking, isTrue);
      expect(c.target, isNotNull);
      advance(c, 10);
      expect(c.isBlinking, isFalse);
      expect(c.strokeDp, 2);
    });

    test('with no target there is nothing to blink', () {
      final c = contour()..blink();
      expect(c.isBlinking, isFalse);
    });

    test('a new target stops the blink of the previous one', () {
      final c = contour()
        ..follow(objectAt(10, 5))
        ..blink()
        ..follow(objectAt(12, 5, order: 2));
      expect(c.isBlinking, isFalse);
    });

    test('losing the target stops it too', () {
      final c = contour()
        ..follow(objectAt(10, 5))
        ..blink()
        ..follow(null);
      expect(c.isBlinking, isFalse);
    });
  });

  group('the silhouette', () {
    /// How many pixels of [size] are painted when [paint] draws on a canvas.
    Future<int> painted(
      void Function(Canvas) paint, {
      int size = 160,
    }) async {
      final recorder = PictureRecorder();
      paint(Canvas(recorder));
      final image = await recorder.endRecording().toImage(size, size);
      final bytes = (await image.toByteData())!;
      var count = 0;
      for (var i = 3; i < bytes.lengthInBytes; i += 4) {
        if (bytes.getUint8(i) != 0) count++;
      }
      return count;
    }

    test('the contour of a sprite paints something in gold', () async {
      final house = objectAt(10, 5);
      final c = contour()..follow(house);
      final count = await painted((canvas) {
        canvas.translate(20, 20);
        c.render(canvas);
      });
      expect(count, greaterThan(0));
    });

    test('no target paints nothing', () async {
      final c = contour();
      expect(await painted(c.render), 0);
    });

    test('a thicker line paints more (the blink)', () async {
      final house = objectAt(10, 5);
      final c = contour()..follow(house);
      final normal = await painted((canvas) {
        canvas.translate(20, 20);
        c.render(canvas);
      });
      c.blink();
      final blinking = await painted((canvas) {
        canvas.translate(20, 20);
        c.render(canvas);
      });
      expect(blinking, greaterThan(normal));
    });

    test('the actor paints its body, wider', () async {
      final dog = DogTestComponent(
        base: const MapPoint(x: 10, y: 5),
        rules: rules,
        projection: projection,
        order: 49,
      );
      final thin = await painted(
        (canvas) => dog.paintSilhouette(
          canvas,
          outset: 0,
          color: AppColors.gold,
        ),
      );
      final wide = await painted(
        (canvas) => dog.paintSilhouette(
          canvas,
          outset: 4,
          color: AppColors.gold,
        ),
      );
      expect(wide, greaterThan(thin));
    });

    test('a sprite is painted in a single colour', () async {
      final house = objectAt(10, 5);
      final recorder = PictureRecorder();
      house.paintSilhouette(
        Canvas(recorder),
        outset: 2,
        color: AppColors.gold,
      );
      final image = await recorder.endRecording().toImage(160, 160);
      final bytes = (await image.toByteData())!;
      final colours = <int>{};
      for (var i = 0; i < bytes.lengthInBytes; i += 4) {
        if (bytes.getUint8(i + 3) == 255) {
          colours.add(
            bytes.getUint8(i) << 16 |
                bytes.getUint8(i + 1) << 8 |
                bytes.getUint8(i + 2),
          );
        }
      }
      expect(colours, everyElement(0xD9B24A));
    });
  });

  test('the position helper in these tests is the projection of the base', () {
    final house = objectAt(10, 5);
    final screen = projection.toScreen(const MapPoint(x: 10, y: 5));
    expect(
      ScreenPoint(x: house.position.x, y: house.position.y),
      screen,
    );
  });
}
