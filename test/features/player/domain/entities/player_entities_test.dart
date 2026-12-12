import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_art_index.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';

void main() {
  group('PlayerAnimation', () {
    test('has the 18 animations of the spec, without riding', () {
      expect(PlayerAnimation.values, hasLength(18));
      expect(PlayerAnimation.values.map((a) => a.wire), [
        'idle',
        'walk',
        'run',
        'walk-tired',
        'sleep',
        'dig',
        'sow',
        'water',
        'harvest',
        'gather',
        'milk',
        'shear',
        'brush',
        'pet',
        'cook',
        'eat',
        'talk',
        'celebrate',
      ]);
    });

    test('is found by the name it has in the data', () {
      for (final animation in PlayerAnimation.values) {
        expect(PlayerAnimation.fromWire(animation.wire), animation);
      }
    });

    test('a name it does not know, or another spelling, is not found', () {
      expect(PlayerAnimation.fromWire('ride'), isNull);
      expect(PlayerAnimation.fromWire('walkTired'), isNull);
      expect(PlayerAnimation.fromWire('Idle'), isNull);
      expect(PlayerAnimation.fromWire(''), isNull);
    });
  });

  group('PlayerAnimationSpec', () {
    test('its frames are its seconds at the frames per second given', () {
      const water = PlayerAnimationSpec(
        animation: PlayerAnimation.water,
        seconds: 1.17,
        loop: false,
        tools: ['watering-can'],
      );
      const run = PlayerAnimationSpec(
        animation: PlayerAnimation.run,
        seconds: 0.67,
        loop: true,
        tools: [],
      );

      expect(water.frames(12), 14);
      expect(run.frames(12), 8);
    });

    test('its tool by default is the first one, or none', () {
      const dig = PlayerAnimationSpec(
        animation: PlayerAnimation.dig,
        seconds: 1,
        loop: false,
        tools: ['hoe', 'spade'],
      );
      const sow = PlayerAnimationSpec(
        animation: PlayerAnimation.sow,
        seconds: 1,
        loop: false,
        tools: [],
      );

      expect(dig.defaultTool, 'hoe');
      expect(sow.defaultTool, isNull);
    });
  });

  group('PlayerCatalog', () {
    const brown = ColorRamp(
      id: 'brown',
      colors: [Rgb(20, 10, 5), Rgb(90, 60, 40), Rgb(200, 170, 140)],
    );
    const tone3 = ColorRamp(
      id: 'tone-3',
      colors: [Rgb(60, 40, 30), Rgb(150, 110, 90), Rgb(240, 210, 190)],
    );
    const idle = PlayerAnimationSpec(
      animation: PlayerAnimation.idle,
      seconds: 1,
      loop: true,
      tools: [],
    );
    const look = PlayerLook(
      silhouette: 's1',
      skinTone: 'tone-3',
      hairstyle: 'short',
      hairColor: 'brown',
      outfit: 'workwear',
    );
    const catalog = PlayerCatalog(
      fps: 12,
      silhouettes: ['s1', 's2'],
      skinTones: [tone3],
      hairstyles: ['short'],
      hairColors: [brown],
      outfits: ['workwear'],
      tools: ['hoe'],
      animations: [idle],
      defaultLook: look,
    );

    test('finds the spec of an animation, or none', () {
      expect(catalog.specOf(PlayerAnimation.idle), idle);
      expect(catalog.specOf(PlayerAnimation.dig), isNull);
    });

    test('finds a ramp of skin or of hair by its id, or none', () {
      expect(catalog.skinToneRamp('tone-3'), tone3);
      expect(catalog.hairColorRamp('brown'), brown);
      expect(catalog.skinToneRamp('brown'), isNull);
      expect(catalog.hairColorRamp('tone-3'), isNull);
    });

    test('two catalogs with the same values are equal', () {
      const same = PlayerCatalog(
        fps: 12,
        silhouettes: ['s1', 's2'],
        skinTones: [tone3],
        hairstyles: ['short'],
        hairColors: [brown],
        outfits: ['workwear'],
        tools: ['hoe'],
        animations: [idle],
        defaultLook: look,
      );

      expect(same, catalog);
      expect(
        catalog ==
            const PlayerCatalog(
              fps: 12,
              silhouettes: ['s1'],
              skinTones: [tone3],
              hairstyles: ['short'],
              hairColors: [brown],
              outfits: ['workwear'],
              tools: ['hoe'],
              animations: [idle],
              defaultLook: look,
            ),
        isFalse,
      );
    });
  });

  group('PlayerLook', () {
    test('two looks are equal only when every part is', () {
      const look = PlayerLook(
        silhouette: 's1',
        skinTone: 'tone-3',
        hairstyle: 'short',
        hairColor: 'brown',
        outfit: 'workwear',
      );

      expect(
        look,
        const PlayerLook(
          silhouette: 's1',
          skinTone: 'tone-3',
          hairstyle: 'short',
          hairColor: 'brown',
          outfit: 'workwear',
        ),
      );
      expect(look == look.copyWith(outfit: 'rain'), isFalse);
      expect(look.copyWith(hairColor: 'grey').hairColor, 'grey');
      expect(look.copyWith(hairColor: 'grey').outfit, 'workwear');
    });
  });

  group('PlayerLayer', () {
    test('the name of the model of each kind of layer', () {
      expect(const PlayerLayer.body('s1').modelId, 'player-body-s1');
      expect(const PlayerLayer.features('s2').modelId, 'player-features-s2');
      expect(
        const PlayerLayer.outfit('workwear', 's1').modelId,
        'player-outfit-workwear-s1',
      );
      expect(
        const PlayerLayer.hair('short', 's2').modelId,
        'player-hair-short-s2',
      );
      expect(
        const PlayerLayer.tool('watering-can').modelId,
        'player-tool-watering-can',
      );
    });

    test('knows its kind', () {
      expect(const PlayerLayer.body('s1').kind, LayerKind.body);
      expect(const PlayerLayer.features('s1').kind, LayerKind.features);
      expect(const PlayerLayer.outfit('rain', 's1').kind, LayerKind.outfit);
      expect(const PlayerLayer.hair('bun', 's1').kind, LayerKind.hair);
      expect(const PlayerLayer.tool('hoe').kind, LayerKind.tool);
    });

    test('two layers of the same model are equal', () {
      expect(
        const PlayerLayer.hair('bun', 's1'),
        const PlayerLayer.hair('bun', 's1'),
      );
      expect(
        const PlayerLayer.hair('bun', 's1') ==
            const PlayerLayer.hair('bun', 's2'),
        isFalse,
      );
    });
  });

  group('PlayerArtIndex', () {
    const index = PlayerArtIndex({
      'player-tool-hoe': {
        PlayerAnimation.dig: {AnimalFacing.s: 12, AnimalFacing.ne: 12},
      },
    });

    test('knows which models it has', () {
      expect(index.has('player-tool-hoe'), isTrue);
      expect(index.has('player-tool-spade'), isFalse);
    });

    test('gives the frames of a clip, or none', () {
      expect(
        index.frameCount(
          'player-tool-hoe',
          PlayerAnimation.dig,
          AnimalFacing.s,
        ),
        12,
      );
      expect(
        index.frameCount(
          'player-tool-hoe',
          PlayerAnimation.dig,
          AnimalFacing.n,
        ),
        isNull,
      );
      expect(
        index.frameCount(
          'player-tool-hoe',
          PlayerAnimation.idle,
          AnimalFacing.s,
        ),
        isNull,
      );
      expect(
        index.frameCount(
          'player-body-s1',
          PlayerAnimation.idle,
          AnimalFacing.s,
        ),
        isNull,
      );
    });
  });

  group('failures', () {
    test('an invalid catalog lists its issues in its message', () {
      const failure = PlayerCatalogFailure([
        DesignDataIssue(
          file: 'player_catalog.json',
          path: 'outfits',
          reason: 'must have 12 items',
        ),
      ]);

      expect(failure.message, contains('player_catalog.json'));
      expect(failure.message, contains('outfits'));
      expect(failure.message, contains('must have 12 items'));
      expect(failure.issues, hasLength(1));
    });

    test('an empty catalog names its file', () {
      const failure = EmptyPlayerCatalogFailure('player_catalog.json');

      expect(failure.message, contains('player_catalog.json'));
      expect(failure, const EmptyPlayerCatalogFailure('player_catalog.json'));
    });

    test('a failure of the art names the layer', () {
      const failure = PlayerArtFailure(
        PlayerLayer.hair('bun', 's1'),
        'atlas missing',
      );

      expect(failure.message, contains('player-hair-bun-s1'));
      expect(failure.message, contains('atlas missing'));
      expect(failure.layer, const PlayerLayer.hair('bun', 's1'));
    });

    test('with no player there is a failure of its own', () {
      expect(const NoPlayerFailure(), const NoPlayerFailure());
      expect(const NoPlayerFailure().message, isNotEmpty);
    });
  });
}
