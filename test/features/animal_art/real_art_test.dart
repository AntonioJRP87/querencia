import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/data/datasources/animal_art_source.dart';
import 'package:querencia/features/animal_art/data/datasources/animal_catalog_source.dart';
import 'package:querencia/features/animal_art/data/repositories/animal_art_repository_impl.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_set.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/usecases/load_animal_art.dart';

import '../../support/fake_app_logger.dart';
import '../../support/fake_asset_bundle.dart';

/// The art that is in the repository (`assets/sprites/`), read from the disk
/// and loaded as the game loads it: if someone brings art that the game
/// cannot use, these tests fail and the continuous integration blocks it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// A bundle with the files of the disk that the game asks for.
  AssetBundle diskBundle() {
    final texts = <String, String>{
      'assets/data/animal_art.json': File(
        'assets/data/animal_art.json',
      ).readAsStringSync(),
    };
    final binary = <String, ByteData>{};
    for (final entity in Directory(
      'assets/sprites',
    ).listSync(recursive: true).whereType<File>()) {
      if (entity.path.endsWith('.json')) {
        texts[entity.path] = entity.readAsStringSync();
      } else if (entity.path.endsWith('.png')) {
        binary[entity.path] = ByteData.sublistView(entity.readAsBytesSync());
      }
    }
    return FakeAssetBundle(texts, binary: binary);
  }

  late AnimalArtSet art;

  setUpAll(() async {
    final bundle = diskBundle();
    final loadArt = LoadAnimalArt(
      repository: AnimalArtRepositoryImpl(
        catalogSource: AnimalCatalogSource(bundle: bundle),
        artSource: AnimalArtSource(bundle: bundle),
        logger: FakeAppLogger(),
      ),
    );
    final result = await loadArt(
      const LoadAnimalArtParams(animalIds: ['dog', 'hen', 'player']),
    );
    art = result.fold(
      (failure) => throw StateError('The art cannot be loaded: $failure'),
      (loaded) => loaded,
    );
  });

  test(
    'the dog, the hen and the player load with the use case of the game',
    () {
      expect(art.assets.keys, ['dog', 'hen', 'player']);
    },
  );

  test('the player is two tiles high and walks and runs at the speeds of the '
      'game', () {
    final player = art.assets['player']!;
    expect(player.art.heightTiles, 2);
    expect(player.sheet.animations.keys, containsAll(['idle', 'walk', 'run']));
    expect(player.sheet.canvas, 1024);
    expect(player.art.animations['walk'], isNotNull);
  });

  test('every animation of the data is in the model, in eight directions', () {
    for (final asset in art.assets.values) {
      for (final name in asset.art.animations.keys) {
        final animation = asset.sheet.animations[name]!;
        expect(animation.frameCount, greaterThan(0), reason: name);
        for (final facing in AnimalFacing.values) {
          expect(
            animation.frames[facing.name],
            hasLength(animation.frameCount),
            reason: '${asset.art.id} $name ${facing.name}',
          );
        }
      }
    }
  });

  test('the animations are made to loop', () {
    for (final asset in art.assets.values) {
      for (final name in asset.art.animations.keys) {
        expect(
          asset.sheet.animations[name]!.loop,
          isTrue,
          reason: '${asset.art.id} $name',
        );
      }
    }
  });

  test('the hen has no run and the dog has it', () {
    expect(art.assets['dog']!.sheet.animations.containsKey('run'), isTrue);
    expect(art.assets['hen']!.sheet.animations.containsKey('run'), isFalse);
    expect(art.assets['hen']!.sheet.animations.containsKey('eat'), isTrue);
  });

  test('the size of every atlas is the one that the JSON says', () {
    for (final asset in art.assets.values) {
      for (final atlas in asset.sheet.atlases) {
        final bytes = asset.atlasBytes[atlas.file]!;
        final header = ByteData.sublistView(Uint8List.fromList(bytes));
        // A PNG has its width and height in the first chunk, after the
        // 8 bytes of the signature and the 8 of the chunk header.
        expect(header.getUint32(16), atlas.width, reason: atlas.file);
        expect(header.getUint32(20), atlas.height, reason: atlas.file);
      }
    }
  });

  test('every frame is inside its atlas', () {
    for (final asset in art.assets.values) {
      final sizes = {
        for (final atlas in asset.sheet.atlases) atlas.name: atlas,
      };
      for (final animation in asset.sheet.animations.values) {
        for (final frames in animation.frames.values) {
          for (final frame in frames) {
            final atlas = sizes[frame.atlas]!;
            expect(frame.rect.x, greaterThanOrEqualTo(0), reason: frame.name);
            expect(frame.rect.y, greaterThanOrEqualTo(0), reason: frame.name);
            expect(
              frame.rect.x + frame.rect.width,
              lessThanOrEqualTo(atlas.width),
              reason: frame.name,
            );
            expect(
              frame.rect.y + frame.rect.height,
              lessThanOrEqualTo(atlas.height),
              reason: frame.name,
            );
          }
        }
      }
    }
  });

  test('the atlases that the JSON names are the PNG files that are there', () {
    for (final asset in art.assets.values) {
      final onDisk = Directory('assets/sprites/${asset.art.model}')
          .listSync()
          .map((e) => e.path.split('/').last)
          .where((name) => name.endsWith('.png'))
          .toSet();
      expect(onDisk, asset.sheet.atlases.map((a) => a.file).toSet());
    }
  });

  test('the folder says where the art comes from', () {
    final note = File('assets/sprites/PROVENANCE.md').readAsStringSync();

    expect(note, contains('actions/runs/'));
    expect(note, contains('Commit of the tool:'));
    expect(note, contains('Blender:'));
  });

  test('only the dev flavor has the art in its package', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    for (final folder in [
      'assets/sprites/',
      'assets/sprites/border-collie/',
      'assets/sprites/hen/',
      'assets/sprites/test-player/',
    ]) {
      expect(
        pubspec,
        matches(
          RegExp(
            '- path: ${RegExp.escape(folder)}\\n\\s+flavors:\\n\\s+- dev\\n',
          ),
        ),
        reason: folder,
      );
    }
    // The folder is not listed as an asset for every flavor.
    expect(pubspec, isNot(contains('    - assets/sprites')));
  });

  test('the art is the one of the model that animal_art.json names', () {
    final catalog = File('assets/data/animal_art.json').readAsStringSync();
    for (final model in ['border-collie', 'hen', 'test-player']) {
      expect(catalog, contains('"model": "$model"'));
      expect(File('assets/sprites/$model/$model.json').existsSync(), isTrue);
    }
  });
}
