import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/game/art/atlas_loader.dart';

/// A PNG of [width] x [height] pixels, made in memory.
Future<Uint8List> makePng(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = const ui.Color(0xFFD9B24A),
  );
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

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
}
