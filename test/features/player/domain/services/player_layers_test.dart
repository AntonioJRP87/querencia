import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';
import 'package:querencia/features/player/domain/services/player_layers.dart';
import 'package:querencia/features/player/domain/services/ramp_sampler.dart';
import 'package:querencia/features/player/domain/services/tint_resolver.dart';

const _look = PlayerLook(
  silhouette: 's1',
  skinTone: 'tone-3',
  hairstyle: 'short',
  hairColor: 'brown',
  outfit: 'workwear',
);

/// The tools of each animation, as the catalog of the game has them.
const Map<PlayerAnimation, List<String>> _tools = {
  PlayerAnimation.dig: ['hoe', 'spade'],
  PlayerAnimation.water: ['watering-can'],
  PlayerAnimation.harvest: ['sickle'],
  PlayerAnimation.gather: ['basket'],
  PlayerAnimation.milk: ['bucket'],
  PlayerAnimation.shear: ['shears'],
  PlayerAnimation.brush: ['brush'],
};

PlayerAnimationSpec _spec(PlayerAnimation animation) => PlayerAnimationSpec(
  animation: animation,
  seconds: 1,
  loop: false,
  tools: _tools[animation] ?? const [],
);

const _skin = ColorRamp(
  id: 'tone-3',
  colors: [Rgb(10, 5, 0), Rgb(120, 80, 60), Rgb(250, 220, 200)],
);
const _hair = ColorRamp(
  id: 'brown',
  colors: [Rgb(0, 0, 0), Rgb(60, 40, 20), Rgb(120, 80, 40), Rgb(200, 160, 120)],
);

const _catalog = PlayerCatalog(
  fps: 12,
  silhouettes: ['s1', 's2'],
  skinTones: [_skin],
  hairstyles: ['short'],
  hairColors: [_hair],
  outfits: ['workwear'],
  tools: ['hoe'],
  animations: [],
  defaultLook: _look,
);

void main() {
  const layers = PlayerLayers();

  group('the layers of a clip', () {
    test('every animation without a tool has body, features, outfit and '
        'hair', () {
      for (final animation in PlayerAnimation.values) {
        if (_tools.containsKey(animation)) continue;

        final result = layers.layersFor(_look, _spec(animation));

        expect(result.getRight().toNullable(), const [
          PlayerLayer.body('s1'),
          PlayerLayer.features('s1'),
          PlayerLayer.outfit('workwear', 's1'),
          PlayerLayer.hair('short', 's1'),
        ], reason: animation.wire);
      }
    });

    test('every animation with a tool adds its tool by default', () {
      for (final entry in _tools.entries) {
        final result = layers.layersFor(_look, _spec(entry.key));

        final got = result.getRight().toNullable()!;
        expect(got, hasLength(5), reason: entry.key.wire);
        expect(got.last, PlayerLayer.tool(entry.value.first));
      }
    });

    test('digging is with the hoe by default and with the spade if asked', () {
      final hoe = layers.layersFor(_look, _spec(PlayerAnimation.dig));
      final spade = layers.layersFor(
        _look,
        _spec(PlayerAnimation.dig),
        tool: 'spade',
      );

      expect(hoe.getRight().toNullable()!.last, const PlayerLayer.tool('hoe'));
      expect(
        spade.getRight().toNullable()!.last,
        const PlayerLayer.tool('spade'),
      );
    });

    test('a tool that the animation does not use is a failure', () {
      final wrongTool = layers.layersFor(
        _look,
        _spec(PlayerAnimation.water),
        tool: 'hoe',
      );
      final noToolAtAll = layers.layersFor(
        _look,
        _spec(PlayerAnimation.sow),
        tool: 'hoe',
      );

      expect(
        wrongTool.getLeft().toNullable(),
        const InvalidToolFailure(PlayerAnimation.water, 'hoe'),
      );
      expect(
        noToolAtAll.getLeft().toNullable(),
        const InvalidToolFailure(PlayerAnimation.sow, 'hoe'),
      );
      expect(
        wrongTool.getLeft().toNullable()!.message,
        'water is not done '
        'with hoe',
      );
    });

    test('the second silhouette has its own layers, and the same tool', () {
      final result = layers.layersFor(
        _look.copyWith(silhouette: 's2', hairstyle: 'bun', outfit: 'rain'),
        _spec(PlayerAnimation.harvest),
      );

      expect(result.getRight().toNullable(), const [
        PlayerLayer.body('s2'),
        PlayerLayer.features('s2'),
        PlayerLayer.outfit('rain', 's2'),
        PlayerLayer.hair('bun', 's2'),
        PlayerLayer.tool('sickle'),
      ]);
    });
  });

  group('the ramp of each layer (RNF-5)', () {
    const tint = TintResolver();

    test('the body has the ramp of the skin tone', () {
      expect(
        tint.rampFor(const PlayerLayer.body('s1'), _look, _catalog),
        _skin,
      );
    });

    test('the hair has the ramp of the hair colour', () {
      expect(
        tint.rampFor(const PlayerLayer.hair('short', 's1'), _look, _catalog),
        _hair,
      );
    });

    test('the features, the outfit and the tool are not tinted', () {
      for (final layer in const [
        PlayerLayer.features('s1'),
        PlayerLayer.outfit('workwear', 's1'),
        PlayerLayer.tool('hoe'),
      ]) {
        expect(tint.rampFor(layer, _look, _catalog), isNull, reason: '$layer');
      }
    });

    test('a look whose tone or colour is not in the catalog has no ramp', () {
      final other = _look.copyWith(skinTone: 'tone-9', hairColor: 'green');

      expect(
        tint.rampFor(const PlayerLayer.body('s1'), other, _catalog),
        isNull,
      );
      expect(
        tint.rampFor(const PlayerLayer.hair('short', 's1'), other, _catalog),
        isNull,
      );
    });
  });

  group('the colour of a ramp', () {
    const sampler = RampSampler();
    const three = ColorRamp(
      id: 'x',
      colors: [Rgb(0, 0, 0), Rgb(100, 50, 10), Rgb(200, 250, 30)],
    );

    test('black gives the first colour and white the last', () {
      expect(sampler.colorAt(0, three), (r: 0.0, g: 0.0, b: 0.0));
      expect(sampler.colorAt(1, three), (r: 200.0, g: 250.0, b: 30.0));
    });

    test('the colours are evenly spaced, with 3, 4 and 5 of them', () {
      expect(sampler.colorAt(0.5, three), (r: 100.0, g: 50.0, b: 10.0));
      expect(sampler.colorAt(0.25, three), (r: 50.0, g: 25.0, b: 5.0));

      const four = ColorRamp(
        id: 'x',
        colors: [Rgb(0, 0, 0), Rgb(30, 30, 30), Rgb(60, 60, 60), Rgb(90, 0, 0)],
      );
      expect(sampler.colorAt(1 / 3, four), (r: 30.0, g: 30.0, b: 30.0));
      expect(sampler.colorAt(5 / 6, four), (r: 75.0, g: 30.0, b: 30.0));

      const five = ColorRamp(
        id: 'x',
        colors: [
          Rgb(0, 0, 0),
          Rgb(40, 0, 0),
          Rgb(80, 0, 0),
          Rgb(120, 0, 0),
          Rgb(160, 0, 0),
        ],
      );
      expect(sampler.colorAt(0.75, five), (r: 120.0, g: 0.0, b: 0.0));
      expect(sampler.colorAt(0.875, five), (r: 140.0, g: 0.0, b: 0.0));
    });

    test('a luminance outside 0 to 1 is clamped', () {
      expect(sampler.colorAt(-0.5, three), sampler.colorAt(0, three));
      expect(sampler.colorAt(1.5, three), sampler.colorAt(1, three));
    });

    test('gives the same colours as the shared vector of Python', () {
      final vector =
          jsonDecode(
                File(
                  'test/fixtures/player/ramp_vector.json',
                ).readAsStringSync(),
              )
              as Map<String, Object?>;
      final cases = (vector['cases']! as List).cast<Map<String, Object?>>();
      expect(cases, isNotEmpty);

      for (final c in cases) {
        final ramp = ColorRamp(
          id: 'v',
          colors: [
            for (final rgb in (c['colors']! as List).cast<List<Object?>>())
              Rgb(rgb[0]! as int, rgb[1]! as int, rgb[2]! as int),
          ],
        );
        final expected = (c['expected']! as List).cast<num>();
        final got = sampler.colorAt((c['luminance']! as num).toDouble(), ramp);

        expect(got.r, closeTo(expected[0], 1e-9), reason: '$c');
        expect(got.g, closeTo(expected[1], 1e-9), reason: '$c');
        expect(got.b, closeTo(expected[2], 1e-9), reason: '$c');
      }
    });
  });
}
