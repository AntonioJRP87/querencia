import 'dart:typed_data';
import 'dart:ui' as ui;

/// A coloured rectangle of an atlas made in memory.
typedef AtlasFill = ({ui.Rect rect, ui.Color color});

/// A PNG of [width] x [height] pixels, transparent but for the [fills]. With no
/// fills it is all of one gold colour.
///
/// Call it inside `tester.runAsync`: it uses the engine to encode.
Future<Uint8List> makePng(
  int width,
  int height, {
  List<AtlasFill>? fills,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final all =
      fills ??
      [
        (
          rect: ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
          color: const ui.Color(0xFFD9B24A),
        ),
      ];
  for (final fill in all) {
    canvas.drawRect(fill.rect, ui.Paint()..color = fill.color);
  }
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// The RGBA pixels of what [draw] paints on a canvas of [width] x [height].
///
/// Call it inside `tester.runAsync`.
Future<Uint8List> paintPixels(
  int width,
  int height,
  void Function(ui.Canvas canvas) draw,
) async {
  final recorder = ui.PictureRecorder();
  draw(ui.Canvas(recorder));
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData();
  image.dispose();
  return data!.buffer.asUint8List();
}

/// The alpha of the pixel ([x], [y]) in [rgba] of a canvas [width] wide.
int alphaAt(Uint8List rgba, int width, int x, int y) =>
    rgba[(y * width + x) * 4 + 3];
