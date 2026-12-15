import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/game/art/atlas_loader.dart';
import '../../support/png_atlas.dart';

void main() {
  late AtlasLoader loader;

  setUp(() => loader = AtlasLoader());
  tearDown(() => loader.dispose());

  test('starts empty', () {
    expect(loader.count, 0);
    expect(loader.bytes, 0);
  });

  testWidgets('decodes the atlases and gives each one by its name', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await loader.load({
        'a.png': await makePng(8, 4),
        'b.png': await makePng(2, 2),
      });
    });

    expect(loader.count, 2);
    expect(loader.image('a.png').width, 8);
    expect(loader.image('a.png').height, 4);
    expect(loader.image('b.png').width, 2);
  });

  testWidgets('counts the bytes as width x height x 4', (tester) async {
    await tester.runAsync(() async {
      await loader.load({
        'a.png': await makePng(8, 4),
        'b.png': await makePng(2, 2),
      });
    });

    expect(loader.bytes, 8 * 4 * 4 + 2 * 2 * 4);
  });

  testWidgets('adds the atlases of a second load to the first', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await loader.load({'a.png': await makePng(4, 4)});
      await loader.load({'b.png': await makePng(4, 4)});
    });

    expect(loader.count, 2);
    expect(loader.bytes, 2 * 4 * 4 * 4);
  });

  testWidgets('does not decode again an atlas it already has', (tester) async {
    await tester.runAsync(() async {
      await loader.load({'a.png': await makePng(4, 4)});
      final first = loader.image('a.png');
      await loader.load({'a.png': await makePng(4, 4)});

      expect(identical(loader.image('a.png'), first), isTrue);
    });

    expect(loader.count, 1);
    expect(loader.bytes, 4 * 4 * 4);
  });

  testWidgets('dispose frees everything and the bytes go back to zero', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await loader.load({'a.png': await makePng(8, 4)});
    });
    final image = loader.image('a.png');

    loader.dispose();

    expect(loader.count, 0);
    expect(loader.bytes, 0);
    expect(image.debugDisposed, isTrue);
  });

  testWidgets('dispose can be called twice', (tester) async {
    await tester.runAsync(() async {
      await loader.load({'a.png': await makePng(2, 2)});
    });

    loader
      ..dispose()
      ..dispose();

    expect(loader.count, 0);
  });

  testWidgets('a PNG that cannot be decoded fails with its name and keeps '
      'nothing of that load', (tester) async {
    await tester.runAsync(() async {
      final good = await makePng(4, 4);

      await expectLater(
        loader.load({
          'good.png': good,
          'bad.png': Uint8List.fromList([1, 2]),
        }),
        throwsA(
          isA<AtlasLoadException>().having((e) => e.atlas, 'atlas', 'bad.png'),
        ),
      );
    });

    expect(loader.count, 0);
    expect(loader.bytes, 0);
  });

  test('asking for an atlas that was not loaded is a state error', () {
    expect(() => loader.image('nope.png'), throwsStateError);
  });

  testWidgets('decodes a lossless WebP atlas like a PNG one (spec 010d)', (
    tester,
  ) async {
    final webp = File(
      'test/fixtures/player/atlas_4x2.webp',
    ).readAsBytesSync();

    await tester.runAsync(
      () => loader.load({'player-body-s1_idle_s_body_00.webp': webp}),
    );

    final image = loader.image('player-body-s1_idle_s_body_00.webp');
    expect((image.width, image.height), (4, 2));
    expect(loader.bytes, 4 * 2 * 4);
    final data = (await tester.runAsync(image.toByteData))!;
    // Left half gold and opaque, right half transparent.
    expect(
      [data.getUint8(0), data.getUint8(1), data.getUint8(2), data.getUint8(3)],
      [0xD9, 0xB2, 0x4A, 255],
    );
    expect(data.getUint8(3 * 4 + 3), 0);
  });
}
