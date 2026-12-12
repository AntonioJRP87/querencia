import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/design_data/domain/entities/design_collection.dart';
import 'package:querencia/features/design_data/domain/validation/schema_validator.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';

/// The real `player_catalog.json` from the disk, with the values approved in
/// the plan of spec 010 (sections 6.1 and 6.2).
void main() {
  late Map<String, Object?> json;

  setUpAll(() {
    json =
        jsonDecode(File('assets/data/player_catalog.json').readAsStringSync())
            as Map<String, Object?>;
  });

  List<Object?> listOf(String key) => json[key]! as List<Object?>;
  List<String> idsOf(String key) => listOf(key)
      .map((item) {
        return item is String ? item : (item! as Map<String, Object?>)['id']!;
      })
      .cast<String>()
      .toList();
  List<Map<String, Object?>> animations() =>
      listOf('animations').cast<Map<String, Object?>>();

  test('follows its schema', () {
    final schema =
        jsonDecode(
              File(
                'assets/data/schemas/player_catalog.schema.json',
              ).readAsStringSync(),
            )
            as Map<String, Object?>;

    final issues = const SchemaValidator().validate(
      file: 'player_catalog.json',
      document: json,
      schema: schema,
    );

    expect(issues, isEmpty);
  });

  test('it is not a collection checked when the app starts', () {
    expect(
      DesignCollection.values.map((collection) => collection.baseName),
      isNot(contains('player_catalog')),
    );
  });

  test('12 frames per second', () {
    expect(json['fps'], 12);
  });

  test('the options of the GDD, with the approved ids', () {
    expect(idsOf('silhouettes'), ['s1', 's2']);
    expect(idsOf('skinTones'), [
      'tone-1',
      'tone-2',
      'tone-3',
      'tone-4',
      'tone-5',
      'tone-6',
    ]);
    expect(idsOf('hairstyles'), [
      'short',
      'buzz',
      'bob',
      'long',
      'ponytail',
      'bun',
      'curly',
      'braid',
    ]);
    expect(idsOf('hairColors'), [
      'black',
      'dark-brown',
      'brown',
      'red',
      'blonde',
      'grey',
    ]);
    expect(idsOf('outfits'), [
      'workwear',
      'garden',
      'herding',
      'rain',
      'winter',
      'summer',
      'market',
      'festive',
      'woodland',
      'apron',
      'overalls',
      'knitwear',
    ]);
    expect(idsOf('tools'), [
      'hoe',
      'spade',
      'watering-can',
      'sickle',
      'bucket',
      'shears',
      'brush',
      'basket',
    ]);
  });

  test('every ramp has from 3 to 5 colours #RRGGBB', () {
    final colour = RegExp(r'^#[0-9a-fA-F]{6}$');
    for (final key in ['skinTones', 'hairColors']) {
      for (final item in listOf(key).cast<Map<String, Object?>>()) {
        final ramp = (item['ramp']! as List<Object?>).cast<String>();
        expect(ramp.length, inInclusiveRange(3, 5), reason: '${item['id']}');
        for (final c in ramp) {
          expect(colour.hasMatch(c), isTrue, reason: '${item['id']} $c');
        }
      }
    }
  });

  test('the look by default is s1, tone 3, short, brown and workwear', () {
    expect(json['defaultLook'], {
      'silhouette': 's1',
      'skinTone': 'tone-3',
      'hairstyle': 'short',
      'hairColor': 'brown',
      'outfit': 'workwear',
    });
  });

  test('the 18 animations, in the order of the code', () {
    expect(
      animations().map((a) => a['id']),
      PlayerAnimation.values.map((a) => a.wire),
    );
  });

  test('the approved durations, loops and tools (plan, 6.1)', () {
    final table = {
      for (final a in animations())
        a['id']: (
          a['seconds'],
          a['loop'],
          (a['tools']! as List<Object?>).join(','),
        ),
    };

    expect(table, {
      'idle': (1, true, ''),
      'walk': (1, true, ''),
      'run': (0.67, true, ''),
      'walk-tired': (1.33, true, ''),
      'sleep': (2, true, ''),
      'dig': (1, false, 'hoe,spade'),
      'sow': (1, false, ''),
      'water': (1.17, false, 'watering-can'),
      'harvest': (0.83, false, 'sickle'),
      'gather': (0.83, false, 'basket'),
      'milk': (1.17, false, 'bucket'),
      'shear': (1, false, 'shears'),
      'brush': (1, false, 'brush'),
      'pet': (1, false, ''),
      'cook': (1.17, false, ''),
      'eat': (1, false, ''),
      'talk': (0.83, false, ''),
      'celebrate': (1.17, false, ''),
    });
  });

  test('230 frames per direction at 12 frames per second', () {
    final frames = animations()
        .map((a) => ((a['seconds']! as num) * 12).round())
        .fold<int>(0, (sum, f) => sum + f);

    expect(frames, 230);
  });

  test('the animations played once last from 0.6 to 1.2 s', () {
    for (final a in animations().where((a) => a['loop'] == false)) {
      expect(
        (a['seconds']! as num).toDouble(),
        inInclusiveRange(0.6, 1.2),
        reason: '${a['id']}',
      );
    }
  });
}
