import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/game/controls/components/dog_test_component.dart';
import 'package:querencia/game/controls/components/player_test_component.dart';
import 'package:querencia/game/controls/components/provisional_actor_component.dart';
import 'package:querencia/game/map/depth_priority.dart';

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

  PlayerTestComponent player({
    MapPoint base = const MapPoint(x: 10, y: 5),
    int order = 48,
  }) => PlayerTestComponent(
    base: base,
    rules: rules,
    projection: projection,
    order: order,
  );

  DogTestComponent dog({
    MapPoint base = const MapPoint(x: 10, y: 5),
    int order = 49,
  }) => DogTestComponent(
    base: base,
    rules: rules,
    projection: projection,
    order: order,
  );

  ScreenPoint on(PositionComponent c) =>
      ScreenPoint(x: c.position.x, y: c.position.y);

  group('the test player', () {
    test('stands with the bottom centre of its body on its base', () {
      final actor = player();
      final expected = projection.toScreen(const MapPoint(x: 10, y: 5));

      expect(actor.anchor, Anchor.bottomCenter);
      expect(actor.position.x, closeTo(expected.x, 1e-9));
      expect(actor.position.y, closeTo(expected.y, 1e-9));
      expect(actor.base, const MapPoint(x: 10, y: 5));
    });

    test('is a capsule as wide as its base and one and a half tiles high', () {
      final actor = player();

      // The base is 0.5 tiles: a quarter of the width of the tile of 128.
      expect(actor.size.x, 0.5 * rules.tileWidth / 2);
      expect(actor.size.y, 1.5 * rules.tileHeight);
      expect(actor.shape, ActorShape.capsule);
    });

    test('is blue and has diagonal warning stripes', () {
      final actor = player();

      expect(actor.bodyColor, const Color(0xFF3F6FA8));
      expect(actor.mark, ProvisionalMark.diagonalStripes);
    });

    test('is drawn by the depth of its base, as the objects of the map', () {
      final actor = player(base: const MapPoint(x: 12, y: 7));

      expect(
        actor.priority,
        depthPriority(base: const MapPoint(x: 12, y: 7), order: 48),
      );
    });

    test('moves with its base: its place and its priority follow', () {
      final actor = player()..base = const MapPoint(x: 20, y: 8);
      final expected = projection.toScreen(const MapPoint(x: 20, y: 8));

      expect(actor.position.x, closeTo(expected.x, 1e-9));
      expect(actor.position.y, closeTo(expected.y, 1e-9));
      expect(
        actor.priority,
        depthPriority(base: const MapPoint(x: 20, y: 8), order: 48),
      );
    });

    test('goes behind an object that is lower on the screen and in front of '
        'one that is higher', () {
      final actor = player();
      const behindIt = MapObject(
        id: 1,
        name: 'casa',
        graphicId: 4,
        base: MapPoint(x: 11, y: 6),
        order: 0,
      );
      const inFrontOfIt = MapObject(
        id: 2,
        name: 'arbol',
        graphicId: 5,
        base: MapPoint(x: 9, y: 4),
        order: 1,
      );

      expect(
        actor.priority,
        lessThan(depthPriority(base: behindIt.base, order: behindIt.order)),
      );
      expect(
        actor.priority,
        greaterThan(
          depthPriority(base: inFrontOfIt.base, order: inFrontOfIt.order),
        ),
      );
    });

    test('goes in front of an object whose base is at the same height', () {
      // It takes the order after the objects of the map, so it wins the tie.
      final actor = player();
      final tie = depthPriority(base: const MapPoint(x: 10, y: 5), order: 47);

      expect(actor.priority, greaterThan(tie));
    });

    test('can be drawn', () {
      final recorder = PictureRecorder();

      player().render(Canvas(recorder));

      expect(recorder.endRecording(), isNotNull);
    });
  });

  group('the test dog', () {
    test('stands on its base as the player does', () {
      final actor = dog();
      final expected = projection.toScreen(const MapPoint(x: 10, y: 5));

      expect(actor.anchor, Anchor.bottomCenter);
      expect(actor.position.x, closeTo(expected.x, 1e-9));
      expect(actor.position.y, closeTo(expected.y, 1e-9));
    });

    test('is lower than the player and wider than it is high', () {
      final actor = dog();

      expect(actor.size.y, lessThan(player().size.y));
      expect(actor.size.x, greaterThan(player().size.x));
    });

    test('is orange, a rounded box, with warning checks', () {
      final actor = dog();

      expect(actor.bodyColor, const Color(0xFFD9822B));
      expect(actor.shape, ActorShape.rounded);
      expect(actor.mark, ProvisionalMark.checks);
    });

    test('is drawn by the depth of its base, and over the player on a tie', () {
      final player0 = player();
      final dog0 = dog();

      expect(dog0.priority, greaterThan(player0.priority));
    });

    test('moves with its base', () {
      final actor = dog()..base = const MapPoint(x: 3, y: -2);
      final expected = projection.toScreen(const MapPoint(x: 3, y: -2));

      expect(on(actor).x, closeTo(expected.x, 1e-9));
      expect(on(actor).y, closeTo(expected.y, 1e-9));
    });

    test('can be drawn', () {
      final recorder = PictureRecorder();

      dog().render(Canvas(recorder));

      expect(recorder.endRecording(), isNotNull);
    });
  });

  group('the two of them', () {
    test('have different marks, shapes and colours, so they cannot be mixed '
        'up nor taken for the final ones', () {
      final a = player();
      final b = dog();

      expect(a.mark, isNot(b.mark));
      expect(a.shape, isNot(b.shape));
      expect(a.bodyColor, isNot(b.bodyColor));
    });

    test('draw something different', () async {
      final first = await _paint(player());
      final second = await _paint(dog());

      expect(first, isNot(second));
    });

    test('the mark is on top of the body: stripes and checks show other '
        'colours than the body', () async {
      final bytes = await _paint(player());

      // The stripes of the player are yellow and black: both are in the image.
      final colours = <int>{};
      for (var i = 0; i < bytes.length; i += 4) {
        if (bytes[i + 3] == 0) continue;
        colours.add((bytes[i] << 16) | (bytes[i + 1] << 8) | bytes[i + 2]);
      }
      expect(colours.length, greaterThan(2));
    });

    test('are drawn inside their own size', () async {
      final actor = player();
      final recorder = PictureRecorder();
      actor.render(Canvas(recorder));
      final image = await recorder.endRecording().toImage(
        actor.size.x.ceil() + 40,
        actor.size.y.ceil() + 40,
      );
      final data = (await image.toByteData())!;

      // Nothing is drawn at the far right and bottom, past the body.
      final x = image.width - 5;
      final y = image.height - 5;
      expect(data.getUint8((y * image.width + x) * 4 + 3), 0);
    });
  });
}

/// The pixels (RGBA) that [actor] draws on its own, from its top left corner.
Future<List<int>> _paint(ProvisionalActorComponent actor) async {
  final recorder = PictureRecorder();
  actor.render(Canvas(recorder));
  final image = await recorder.endRecording().toImage(
    actor.size.x.ceil() + 4,
    actor.size.y.ceil() + 4,
  );
  final data = (await image.toByteData())!;
  return data.buffer.asUint8List().toList();
}
