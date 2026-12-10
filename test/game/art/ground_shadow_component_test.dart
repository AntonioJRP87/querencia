import 'dart:typed_data';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/game/art/ground_shadow_component.dart';
import 'package:querencia/game/map/depth_priority.dart';

import '../../support/png_atlas.dart';

void main() {
  GroundShadowComponent shadow({double bodyWidth = 100}) =>
      GroundShadowComponent(
        bodyWidth: bodyWidth,
        widthRatio: 0.7,
        heightRatio: 0.35,
        opacity: 0.35,
      );

  test('is an ellipse of 70 % of the body wide and 35 % of it high', () {
    final component = shadow();

    expect(component.size.x, closeTo(70, 1e-9));
    expect(component.size.y, closeTo(35, 1e-9));
  });

  test('is centred on its position', () {
    expect(shadow().anchor, Anchor.center);
  });

  test('is drawn above the ground and below every actor', () {
    final component = shadow();

    expect(component.priority, markerPriority);
    expect(component.priority, greaterThan(groundPriority));
    expect(
      component.priority,
      lessThan(depthPriority(base: _origin, order: 0)),
    );
  });

  test('a body that is not wide has no shadow to draw', () {
    expect(shadow(bodyWidth: 0).size, Vector2.zero());
    expect(shadow(bodyWidth: double.nan).size, Vector2.zero());
    expect(shadow(bodyWidth: -3).size, Vector2.zero());
  });

  group('the drawing', () {
    const side = 100;

    Future<Uint8List> paint(WidgetTester tester) async {
      late Uint8List pixels;
      await tester.runAsync(() async {
        pixels = await paintPixels(side, side, (canvas) {
          // Flame puts the top-left corner half the size before the position.
          canvas.translate(50 - 35, 50 - 17.5);
          shadow().render(canvas);
        });
      });
      return pixels;
    }

    testWidgets('has the opacity of the rules in its middle', (tester) async {
      final pixels = await paint(tester);

      expect(alphaAt(pixels, side, 50, 50), closeTo(0.35 * 255, 3));
    });

    testWidgets('is not pure black: it is the dark tone of the palette', (
      tester,
    ) async {
      final pixels = await paint(tester);
      const offset = (50 * side + 50) * 4;

      final rgb = pixels.sublist(offset, offset + 3);
      // The colour is premultiplied by the alpha: compare it unpremultiplied.
      final alpha = pixels[offset + 3] / 255;
      final colour = [for (final c in rgb) (c / alpha).round()];

      expect(colour[0], closeTo((AppColors.ink.r * 255).round(), 3));
      expect(colour[1], closeTo((AppColors.ink.g * 255).round(), 3));
      expect(colour[2], closeTo((AppColors.ink.b * 255).round(), 3));
      expect(colour, isNot([0, 0, 0]));
    });

    testWidgets('has a soft edge: it fades out instead of cutting', (
      tester,
    ) async {
      final pixels = await paint(tester);

      // The ellipse reaches x = 15..85. Around its edge the alpha has
      // intermediate values, and far outside there is nothing.
      final edge = [
        for (var x = 8; x <= 22; x++) alphaAt(pixels, side, x, 50),
      ];
      expect(edge.where((a) => a > 5 && a < 80), hasLength(greaterThan(3)));
      expect(alphaAt(pixels, side, 2, 50), 0);
    });

    testWidgets('is wider than it is high', (tester) async {
      final pixels = await paint(tester);

      // 30 px to the side of the middle is inside; 30 px above is not.
      expect(alphaAt(pixels, side, 80, 50), greaterThan(20));
      expect(alphaAt(pixels, side, 50, 20), 0);
    });
  });
}

const MapPoint _origin = MapPoint.zero;
