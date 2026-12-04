import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/game/map/camera_fit.dart';

void main() {
  const tileWidth = 128.0;
  const tileHeight = 64.0;

  CameraFit fit(double width, double height, {int tiles = 12}) => fitMap(
    canvasWidth: width,
    canvasHeight: height,
    widthInTiles: tiles,
    heightInTiles: tiles,
    tileWidth: tileWidth,
    tileHeight: tileHeight,
  );

  // The map of 12 × 12 measures 1536 × 768 logical pixels.
  const mapWidth = 1536.0;
  const mapHeight = 768.0;

  group('fitMap', () {
    test('the centre is the middle of the drawn map', () {
      final result = fit(800, 360);

      expect(result.center.x, mapWidth / 2);
      expect(result.center.y, mapHeight / 2);
    });

    test('the centre follows a map that is not square', () {
      final result = fitMap(
        canvasWidth: 800,
        canvasHeight: 360,
        widthInTiles: 4,
        heightInTiles: 2,
        tileWidth: tileWidth,
        tileHeight: tileHeight,
      );

      // The box is 384 × 192, so its middle is (192, 96).
      expect(result.center.x, 192);
      expect(result.center.y, 96);
    });

    for (final (name, width, height) in [
      ('16:9', 1280.0, 720.0),
      ('18:9', 1440.0, 720.0),
      ('20:9', 1600.0, 720.0),
      ('a small phone', 640.0, 360.0),
      ('a tablet', 1024.0, 768.0),
    ]) {
      test('the whole map fits, without being deformed, in $name', () {
        final result = fit(width, height);

        expect(mapWidth * result.zoom, lessThanOrEqualTo(width));
        expect(mapHeight * result.zoom, lessThanOrEqualTo(height));
        // It uses the room it has: one side is almost full.
        final fullest = [
          mapWidth * result.zoom / width,
          mapHeight * result.zoom / height,
        ].reduce((a, b) => a > b ? a : b);
        expect(fullest, closeTo(0.95, 1e-9));
      });
    }

    test('the zoom is the same on both axes: only one number', () {
      final result = fit(1600, 720);

      // On 20:9 the height decides: 720 * 0.95 / 768.
      expect(result.zoom, closeTo(720 * 0.95 / mapHeight, 1e-12));
    });

    test('on a tall canvas the width decides', () {
      final result = fit(400, 800);

      expect(result.zoom, closeTo(400 * 0.95 / mapWidth, 1e-12));
    });

    test('a bigger canvas gives a bigger zoom, in the same proportion', () {
      expect(fit(2560, 1440).zoom, closeTo(2 * fit(1280, 720).zoom, 1e-12));
    });

    test('a canvas with no size yet does not break: zoom 1', () {
      for (final (w, h) in [(0.0, 0.0), (0.0, 360.0), (800.0, -1.0)]) {
        final result = fit(w, h);

        expect(result.zoom, 1);
        expect(result.center.x, mapWidth / 2);
      }
    });

    test('an empty map does not break either', () {
      final result = fit(800, 360, tiles: 0);

      expect(result.zoom, 1);
    });
  });

  group('fitDrawing', () {
    // The big map is drawn 6208 × 1184 px.
    CameraFit drawing(double width, double height) => fitDrawing(
      canvasWidth: width,
      canvasHeight: height,
      drawingWidth: 6208,
      drawingHeight: 1184,
    );

    test('the centre is the middle of the drawing', () {
      final result = drawing(800, 360);

      expect(result.center.x, 3104);
      expect(result.center.y, 592);
    });

    test(
      'the zoom is the one of the tighter axis, with the share of margin',
      () {
        final result = drawing(800, 360);

        // Wide: 800 / 6208 is smaller than 360 / 1184.
        expect(result.zoom, closeTo(800 / 6208 * 0.95, 1e-12));
      },
    );

    test(
      'a very tall canvas is tight in the width and a wide one in the height',
      () {
        expect(drawing(400, 900).zoom, closeTo(400 / 6208 * 0.95, 1e-12));
        expect(drawing(6400, 300).zoom, closeTo(300 / 1184 * 0.95, 1e-12));
      },
    );

    test('shows the whole drawing, never deformed', () {
      for (final (w, h) in const [
        (800.0, 360.0),
        (720.0, 360.0),
        (840.0, 360.0),
      ]) {
        final result = drawing(w, h);

        expect(6208 * result.zoom, lessThanOrEqualTo(w));
        expect(1184 * result.zoom, lessThanOrEqualTo(h));
      }
    });

    test('with no canvas the zoom is 1', () {
      expect(drawing(0, 360).zoom, 1);
      expect(drawing(800, 0).zoom, 1);
    });

    test('with an empty drawing the zoom is 1', () {
      final result = fitDrawing(
        canvasWidth: 800,
        canvasHeight: 360,
        drawingWidth: 0,
        drawingHeight: 0,
      );

      expect(result.zoom, 1);
    });
  });
}
