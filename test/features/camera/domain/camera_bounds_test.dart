import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/camera/domain/entities/camera_view.dart';
import 'package:querencia/features/camera/domain/services/camera_bounds.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/entities/walkable_area.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';

void main() {
  const rules = MapRules(
    tileWidth: 128,
    tileHeight: 64,
    renderScale: 2,
    testObjectBaseTiles: 0.5,
    cameraMarginTiles: 2,
    cameraMarginVerticalTiles: 2,
  );

  /// The zone of the big map: 6208 × 1184 px drawn, with a border of 128 px.
  final zone = WalkableArea.fromScreenRect(
    const ScreenRect(left: 128, top: 128, right: 6080, bottom: 1056),
    IsometricProjection.forStaggered(rules: rules),
  );

  group('CameraView', () {
    test('is the size of the canvas seen through the zoom', () {
      final view = CameraView.forCanvas(
        center: const ScreenPoint(x: 100, y: 50),
        canvasWidth: 800,
        canvasHeight: 360,
        zoom: 2,
      );

      expect(view.width, 400);
      expect(view.height, 180);
      expect(view.center, const ScreenPoint(x: 100, y: 50));
    });

    test('a zoom of 1 shows as much as the canvas', () {
      final view = CameraView.forCanvas(
        center: const ScreenPoint(x: 0, y: 0),
        canvasWidth: 840,
        canvasHeight: 360,
        zoom: 1,
      );

      expect(view.width, 840);
      expect(view.height, 360);
    });

    test('has the rectangle that it shows around its centre', () {
      const view = CameraView(
        center: ScreenPoint(x: 1000, y: 500),
        width: 800,
        height: 360,
      );

      expect(
        view.rect,
        const ScreenRect(left: 600, top: 320, right: 1400, bottom: 680),
      );
      expect(view.halfWidth, 400);
      expect(view.halfHeight, 180);
    });

    test('compare by value', () {
      const view = CameraView(
        center: ScreenPoint(x: 1, y: 2),
        width: 3,
        height: 4,
      );

      expect(view, view.copyWith());
      expect(view, isNot(view.copyWith(width: 5)));
    });
  });

  group('the bounds of the camera', () {
    test('are the walkable zone and the margin of the rules around it', () {
      final bounds = CameraBounds.forZone(zone, rules);

      // 128 px of margin: with the border of 128 px that is the whole drawing.
      expect(
        bounds.rect,
        const ScreenRect(left: 0, top: 0, right: 6208, bottom: 1184),
      );
    });

    test('follow the margin that the rules say', () {
      final bounds = CameraBounds.forZone(
        zone,
        rules.copyWith(cameraMarginTiles: 1, cameraMarginVerticalTiles: 1),
      );

      expect(
        bounds.rect,
        const ScreenRect(left: 64, top: 64, right: 6144, bottom: 1120),
      );
    });

    test('have their own margin above and below, for the height of what is '
        'seen', () {
      final bounds = CameraBounds.forZone(
        zone,
        rules.copyWith(cameraMarginTiles: 1, cameraMarginVerticalTiles: 1.5),
      );

      expect(
        bounds.rect,
        const ScreenRect(left: 64, top: 32, right: 6144, bottom: 1152),
      );
    });

    test('leave a centre that is inside them as it is', () {
      final bounds = CameraBounds.forZone(zone, rules);

      expect(
        bounds.clamp(const ScreenPoint(x: 3000, y: 600), 400, 180),
        const ScreenPoint(x: 3000, y: 600),
      );
    });

    test(
      'stop the centre so that the edge of what is seen is on the limit',
      () {
        final bounds = CameraBounds.forZone(zone, rules);

        // 800 × 360 seen: half of it is 400 × 180.
        expect(
          bounds.clamp(const ScreenPoint(x: -50, y: -50), 400, 180),
          const ScreenPoint(x: 400, y: 180),
        );
        expect(
          bounds.clamp(const ScreenPoint(x: 9000, y: 9000), 400, 180),
          const ScreenPoint(x: 6208 - 400, y: 1184 - 180),
        );
      },
    );

    test('stop the centre in each axis by its own', () {
      final bounds = CameraBounds.forZone(zone, rules);

      expect(
        bounds.clamp(const ScreenPoint(x: 3000, y: -10), 400, 180),
        const ScreenPoint(x: 3000, y: 180),
      );
      expect(
        bounds.clamp(const ScreenPoint(x: 6000, y: 600), 400, 180),
        const ScreenPoint(x: 5808, y: 600),
      );
    });

    test('centre what is seen when it is bigger than the bounds', () {
      const narrow = CameraBounds(
        ScreenRect(left: 1000, top: 0, right: 1500, bottom: 2000),
      );

      // 800 px seen do not fit in 500 px: the centre is the one of the bounds.
      expect(
        narrow.clamp(const ScreenPoint(x: 0, y: 900), 400, 180),
        const ScreenPoint(x: 1250, y: 900),
      );
      expect(
        narrow.clamp(const ScreenPoint(x: 9999, y: 900), 400, 180),
        const ScreenPoint(x: 1250, y: 900),
      );
    });

    test('a view as wide as the bounds is centred in them', () {
      const exact = CameraBounds(
        ScreenRect(left: 0, top: 0, right: 800, bottom: 360),
      );

      expect(
        exact.clamp(const ScreenPoint(x: 100, y: 10), 400, 180),
        const ScreenPoint(x: 400, y: 180),
      );
    });

    test('compare by value', () {
      expect(
        CameraBounds.forZone(zone, rules),
        CameraBounds.forZone(zone, rules),
      );
    });
  });
}
