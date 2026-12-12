import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/data/models/sprite_sheet_parser.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_failure.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';

import '../../../support/sprite_sheet_json.dart';

void main() {
  const parser = SpriteSheetParser();

  AnimalArtFailure failure(String text) =>
      parser.parse('dog', text).getLeft().toNullable()!;

  test('reads the model, the frames per second and the directions', () {
    final sheet = parser.parse('dog', spriteSheetJson()).toNullable()!;

    expect(sheet.model, 'dog');
    expect(sheet.fps, 12);
    expect(sheet.canvas, 512);
    expect(sheet.directions, [
      's', 'sw', 'w', 'nw', 'n', 'ne', 'e', 'se', //
    ]);
  });

  test('reads the atlases of the body', () {
    final sheet = parser.parse('dog', spriteSheetJson()).toNullable()!;

    expect(sheet.atlases, [
      const SpriteAtlasRef(
        name: 'dog_body_00',
        file: 'dog_body_00.png',
        width: 64,
        height: 64,
      ),
    ]);
  });

  test('reads each animation with its frames in every direction', () {
    final sheet = parser.parse('dog', spriteSheetJson()).toNullable()!;

    expect(sheet.animations.keys, ['idle', 'walk']);
    final walk = sheet.animations['walk']!;
    expect(walk.loop, isTrue);
    expect(walk.frameCount, 3);
    expect(walk.frames.keys, hasLength(8));
    expect(walk.frames['sw'], hasLength(3));
  });

  test('reads the rectangle, the offset and the pivot of a frame', () {
    final sheet = parser.parse('dog', spriteSheetJson()).toNullable()!;
    final frame = sheet.animations['walk']!.frames['e']![2];

    expect(frame.name, 'dog_walk_e_2');
    expect(frame.atlas, 'dog_body_00');
    expect(frame.rect, const PixelRect(x: 20, y: 0, width: 10, height: 12));
    expect(frame.offset, const PixelPoint(100, 120));
    expect(frame.pivotTrimmed, const PixelPoint(156, 136.5));
  });

  test('a format that is not 1 is a wrong format that names the model', () {
    final wrong = failure(spriteSheetJson(format: '2'));

    expect(wrong.problem, AnimalArtProblem.wrongFormat);
    expect(wrong.model, 'dog');
    expect(wrong.message, contains('dog'));
    expect(wrong.message, contains('2'));
  });

  test('a text that is not JSON is invalid', () {
    expect(failure('{oops').problem, AnimalArtProblem.invalidJson);
    expect(failure('[1]').problem, AnimalArtProblem.invalidJson);
  });

  test('a field that is missing or of another type is invalid', () {
    final cases = <String, void Function(Map<String, Object?>)>{
      'fps': (j) => j.remove('fps'),
      'canvas': (j) => j['canvas'] = 3,
      'passes': (j) => j.remove('passes'),
      'directions': (j) => j['directions'] = 'all',
      'animations': (j) => j['animations'] = {},
      'model': (j) => j['model'] = '',
    };
    for (final entry in cases.entries) {
      final wrong = failure(spriteSheetJson(change: entry.value));
      expect(wrong.problem, AnimalArtProblem.invalidJson, reason: entry.key);
      expect(wrong.model, 'dog', reason: entry.key);
    }
  });

  test('a frame without its rectangle says which one', () {
    final wrong = failure(
      spriteSheetJson(
        change: (j) {
          final animations = j['animations']! as List<Object?>;
          final first = animations.first! as Map<String, Object?>;
          final dirs = first['directions']! as Map<String, Object?>;
          final frames = dirs['s']! as List<Object?>;
          (frames.first! as Map<String, Object?>)['body'] = {'atlas': 'x'};
        },
      ),
    );

    expect(wrong.problem, AnimalArtProblem.invalidJson);
    expect(wrong.message, contains('dog_idle_s_0'));
  });

  /// The frame [index] of [animation] facing [direction] in the JSON [j].
  Map<String, Object?> frameIn(
    Map<String, Object?> j,
    String animation,
    String direction,
    int index,
  ) {
    final item = (j['animations']! as List<Object?>)
        .cast<Map<String, Object?>>()
        .firstWhere((a) => a['name'] == animation);
    final frames =
        (item['directions']! as Map<String, Object?>)[direction]!
            as List<Object?>;
    return frames[index]! as Map<String, Object?>;
  }

  group('the layers of the player (spec 010)', () {
    test('a frame with its depth, in tiles from the camera', () {
      final sheet = parser
          .parse(
            'dog',
            spriteSheetJson(
              change: (j) => frameIn(j, 'walk', 'ne', 1)['depth'] = 3.25,
            ),
          )
          .toNullable()!;

      final frame = sheet.animations['walk']!.frames['ne']![1];
      expect(frame.depth, 3.25);
      expect(frame.empty, isFalse);
      expect(frame.rect, const PixelRect(x: 10, y: 0, width: 10, height: 12));
    });

    test('a frame without depth, as the animals have, has none', () {
      final sheet = parser.parse('dog', spriteSheetJson()).toNullable()!;

      expect(sheet.animations['walk']!.frames['ne']![1].depth, isNull);
    });

    test('a frame whose body is empty is an empty frame, with its depth', () {
      final sheet = parser
          .parse(
            'dog',
            spriteSheetJson(
              change: (j) {
                final frame = frameIn(j, 'idle', 'n', 0);
                frame['body'] = {'empty': true};
                frame['depth'] = 2;
              },
            ),
          )
          .toNullable()!;

      final frame = sheet.animations['idle']!.frames['n']![0];
      expect(frame.empty, isTrue);
      expect(frame.name, 'dog_idle_n_0');
      expect(frame.depth, 2.0);
      expect(sheet.animations['idle']!.frames['n']![1].empty, isFalse);
    });

    test('a depth that is not a number is invalid and names the frame', () {
      final wrong = failure(
        spriteSheetJson(
          change: (j) => frameIn(j, 'walk', 's', 0)['depth'] = 'far',
        ),
      );

      expect(wrong.problem, AnimalArtProblem.invalidJson);
      expect(wrong.message, contains('dog_walk_s_0'));
      expect(wrong.message, contains('depth'));
    });

    test('the real art of the dog, the hen and the test player reads as '
        'before: no depth and no empty frame', () {
      for (final model in ['border-collie', 'hen', 'test-player']) {
        final text = File(
          'assets/sprites/$model/$model.json',
        ).readAsStringSync();
        final sheet = parser.parse(model, text).toNullable()!;

        final frames = [
          for (final animation in sheet.animations.values)
            for (final direction in animation.frames.values) ...direction,
        ];
        expect(frames, isNotEmpty, reason: model);
        expect(frames.every((f) => f.depth == null), isTrue, reason: model);
        expect(frames.every((f) => !f.empty), isTrue, reason: model);
      }
    });
  });
}
