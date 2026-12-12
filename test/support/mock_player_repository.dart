import 'dart:typed_data';

import 'package:mocktail/mocktail.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';
import 'package:querencia/features/player/domain/repositories/player_repository.dart';

/// A mocktail double of [PlayerRepository].
class MockPlayerRepository extends Mock implements PlayerRepository {}

/// The look of the tests: the layers `player-body-s1`,
/// `player-features-s1`, `player-outfit-workwear-s1` and
/// `player-hair-short-s1`.
const testPlayerLook = PlayerLook(
  silhouette: 's1',
  skinTone: 'tone-3',
  hairstyle: 'short',
  hairColor: 'brown',
  outfit: 'workwear',
);

/// The layers of [testPlayerLook] without a tool, in the order of
/// `PlayerLayers`.
const testPlayerLookLayers = [
  PlayerLayer.body('s1'),
  PlayerLayer.features('s1'),
  PlayerLayer.outfit('workwear', 's1'),
  PlayerLayer.hair('short', 's1'),
];

/// Frames of each animation of [testPlayerCatalog] at 12 frames per second.
const Map<PlayerAnimation, int> testPlayerFrames = {
  PlayerAnimation.idle: 3,
  PlayerAnimation.walk: 4,
  PlayerAnimation.run: 2,
  PlayerAnimation.walkTired: 5,
  PlayerAnimation.dig: 9,
  PlayerAnimation.pet: 8,
};

/// A small catalog: the animations of [testPlayerFrames], with the hoe and
/// the spade for digging.
final PlayerCatalog testPlayerCatalog = PlayerCatalog(
  fps: 12,
  silhouettes: const ['s1', 's2'],
  skinTones: const [
    ColorRamp(id: 'tone-3', colors: [Rgb(0, 0, 0), Rgb(255, 255, 255)]),
  ],
  hairstyles: const ['short'],
  hairColors: const [
    ColorRamp(id: 'brown', colors: [Rgb(0, 0, 0), Rgb(90, 60, 30)]),
  ],
  outfits: const ['workwear'],
  tools: const ['hoe', 'spade'],
  animations: [
    for (final entry in testPlayerFrames.entries)
      PlayerAnimationSpec(
        animation: entry.key,
        seconds: entry.value / 12,
        loop:
            entry.key != PlayerAnimation.dig &&
            entry.key != PlayerAnimation.pet,
        tools: entry.key == PlayerAnimation.dig
            ? const ['hoe', 'spade']
            : const [],
      ),
  ],
  defaultLook: testPlayerLook,
);

/// The file of the atlas of [animation] in the art of [layer]: each
/// animation of the test sheets has an atlas of its own.
String testAtlasFile(PlayerLayer layer, PlayerAnimation animation) =>
    '${layer.modelId}_${animation.wire}.png';

/// The art of [layer] for the [animations] (by default, all of
/// [testPlayerFrames]) in the 8 directions, each animation in its own atlas
/// of 64 × 64. [emptyFrames] makes those frames empty, like the features
/// seen from the back.
SpriteSheet testLayerSheet(
  PlayerLayer layer, {
  Map<PlayerAnimation, int> animations = testPlayerFrames,
  int fps = 12,
  String? model,
  bool emptyFrames = false,
}) {
  final id = model ?? layer.modelId;
  return SpriteSheet(
    model: id,
    fps: fps,
    canvas: 1024,
    directions: [for (final f in AnimalFacing.values) f.name],
    atlases: [
      for (final animation in animations.keys)
        SpriteAtlasRef(
          name: '${id}_${animation.wire}',
          file: testAtlasFile(layer, animation),
          width: 64,
          height: 64,
        ),
    ],
    animations: {
      for (final entry in animations.entries)
        entry.key.wire: SpriteAnimation(
          name: entry.key.wire,
          loop: true,
          frames: {
            for (final f in AnimalFacing.values)
              f.name: [
                for (var i = 0; i < entry.value; i++)
                  emptyFrames
                      ? SpriteFrame.empty(name: '${id}_${f.name}_$i')
                      : SpriteFrame(
                          name: '${id}_${f.name}_$i',
                          atlas: '${id}_${entry.key.wire}',
                          rect: PixelRect(x: i * 6, y: 0, width: 6, height: 8),
                          offset: const PixelPoint(500, 400),
                          pivotTrimmed: const PixelPoint(12, 112),
                        ),
              ],
          },
        ),
    },
  );
}

/// Bytes that stand for the PNG of [file].
Uint8List testAtlasBytes(String file) =>
    Uint8List.fromList([137, 80, 78, 71, ...file.codeUnits]);
