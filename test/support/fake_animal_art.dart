import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_set.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_rules.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/game/art/art_bundle.dart';

import 'png_atlas.dart';

/// The rules of the animals, with the values of `animal_art.json`.
const AnimalRules fakeAnimalRules = AnimalRules(
  fps: 12,
  idleBelowTilesPerSecond: 0.1,
  playbackMin: 0.8,
  playbackMax: 1.2,
  directionHysteresisDegrees: 10,
  shadowWidthRatio: 0.7,
  shadowHeightRatio: 0.35,
  shadowOpacity: 0.35,
  cullMarginTiles: 1,
  strideTolerance: 0.1,
);

/// The file of the atlas of the fake model [model].
String fakeAtlasFile(String model) => '${model}_body_00.png';

SpriteFrame _frame(String model, String name, int x) => SpriteFrame(
  name: name,
  atlas: '${model}_body_00',
  // 20 x 10 px of the atlas: 10 x 5 logical px.
  rect: PixelRect(x: x, y: 4, width: 20, height: 10),
  offset: const PixelPoint(100, 100),
  pivotTrimmed: const PixelPoint(10, 10),
);

/// A small sheet with the animations of [animations] (name and frame count),
/// eight directions and every frame a block of 20 x 10 px of the atlas.
SpriteSheet fakeSheet({
  String model = 'dog',
  Map<String, int> animations = const {'idle': 2, 'walk': 4, 'run': 4},
}) => SpriteSheet(
  model: model,
  fps: 12,
  canvas: 512,
  directions: [for (final f in AnimalFacing.values) f.name],
  atlases: [
    SpriteAtlasRef(
      name: '${model}_body_00',
      file: fakeAtlasFile(model),
      width: 80,
      height: 20,
    ),
  ],
  animations: {
    for (final entry in animations.entries)
      entry.key: SpriteAnimation(
        name: entry.key,
        loop: true,
        frames: {
          for (final f in AnimalFacing.values)
            f.name: [
              for (var i = 0; i < entry.value; i++)
                _frame(model, '${entry.key}_${f.name}_$i', i.isEven ? 10 : 40),
            ],
        },
      ),
  },
);

/// The dog as `animal_art.json` has it.
const AnimalArt fakeDogArt = AnimalArt(
  id: 'dog',
  model: 'dog',
  heightTiles: 0.6,
  animations: {
    'idle': NominalSpeed.fixed(0),
    'walk': NominalSpeed.fromControls('walkTilesPerSecond'),
    'run': NominalSpeed.fromControls('dogTilesPerSecond'),
  },
);

/// The hen as `animal_art.json` has it.
const AnimalArt fakeHenArt = AnimalArt(
  id: 'hen',
  model: 'hen',
  heightTiles: 0.5,
  animations: {
    'idle': NominalSpeed.fixed(0),
    'walk': NominalSpeed.fixed(0.29),
    'eat': NominalSpeed.fixed(0),
  },
);

/// The test player as `animal_art.json` has it.
const AnimalArt fakePlayerArt = AnimalArt(
  id: 'player',
  model: 'test-player',
  heightTiles: 2,
  animations: {
    'idle': NominalSpeed.fixed(0),
    'walk': NominalSpeed.fromControls('walkTilesPerSecond'),
    'run': NominalSpeed.fromControls('runTilesPerSecond'),
  },
);

/// A bundle with the dog and the hen (and the test player, if asked), drawn
/// from a small atlas made in memory. Call it with `tester.runAsync`.
Future<ArtBundle> fakeArtBundle({bool withPlayer = false}) async {
  final png = await makePng(
    80,
    20,
    fills: [
      (
        rect: const ui.Rect.fromLTWH(10, 4, 20, 10),
        color: const ui.Color(0xFFD9B24A),
      ),
      (
        rect: const ui.Rect.fromLTWH(40, 4, 20, 10),
        color: const ui.Color(0xFFD9B24A),
      ),
    ],
  );
  final set = AnimalArtSet(
    catalog: AnimalCatalog(
      rules: fakeAnimalRules,
      animals: [fakeDogArt, fakeHenArt, if (withPlayer) fakePlayerArt],
    ),
    assets: {
      'dog': AnimalArtAsset(
        art: fakeDogArt,
        sheet: fakeSheet(),
        atlasBytes: {fakeAtlasFile('dog'): png},
      ),
      'hen': AnimalArtAsset(
        art: fakeHenArt,
        sheet: fakeSheet(
          model: 'hen',
          animations: const {'idle': 2, 'walk': 4, 'eat': 2},
        ),
        atlasBytes: {fakeAtlasFile('hen'): png},
      ),
      if (withPlayer)
        'player': AnimalArtAsset(
          art: fakePlayerArt,
          sheet: fakeSheet(model: 'test-player'),
          atlasBytes: {fakeAtlasFile('test-player'): png},
        ),
    },
  );
  return ArtBundle.load(set);
}

/// The fake bundle, freed at the end of the test.
Future<ArtBundle> loadFakeArt(
  WidgetTester tester, {
  bool withPlayer = false,
}) async {
  late ArtBundle bundle;
  await tester.runAsync(
    () async => bundle = await fakeArtBundle(withPlayer: withPlayer),
  );
  addTearDown(bundle.dispose);
  return bundle;
}
