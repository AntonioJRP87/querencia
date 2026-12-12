import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/design_data_folder.dart';

/// Reads the real design data from the disk. If a file does not follow its
/// schema, these tests fail and the continuous integration blocks the change
/// (RF-49).
void main() {
  final data = Directory('assets/data');

  const collections = [
    'animals',
    'crops',
    'neighbors',
    'prices',
    'quests',
    'recipes',
    'schedules',
  ];

  group('the design data of the game', () {
    test('every file follows its schema', () {
      expect(checkDesignDataFolder(data), isEmpty);
    });

    test('the seven collections and the seven rules files exist', () {
      for (final name in [
        ...collections,
        'time_rules',
        'map_rules',
        'controls_rules',
        'camera_rules',
        'action_rules',
        'animal_art',
        'world_scenes',
        'world_time',
        'player_catalog',
      ]) {
        expect(
          File('assets/data/$name.json').existsSync(),
          isTrue,
          reason: name,
        );
        expect(
          File('assets/data/schemas/$name.schema.json').existsSync(),
          isTrue,
          reason: '$name schema',
        );
      }
    });

    test('each collection has a schema version and a list of items', () {
      for (final name in collections) {
        final json =
            jsonDecode(File('assets/data/$name.json').readAsStringSync())
                as Map<String, Object?>;
        expect(json['schemaVersion'], 1, reason: name);
        expect(json['items'], isA<List<Object?>>(), reason: name);
        expect(json['items'], isNotEmpty, reason: '$name has an example');
      }
    });

    test('the map rules have the values of the GDD (section 13)', () {
      final json =
          jsonDecode(File('assets/data/map_rules.json').readAsStringSync())
              as Map<String, Object?>;

      expect(json['tileWidth'], 128);
      expect(json['tileHeight'], 64);
      expect(json['renderScale'], 2);
      expect(json['testObjectBaseTiles'], 0.5);
      expect(json['cameraMarginTiles'], 1);
      expect(json['cameraMarginVerticalTiles'], 1.5);
    });

    test(
      'the controls rules have the values of the GDD (sections 12, 19.5)',
      () {
        final json =
            jsonDecode(
                  File('assets/data/controls_rules.json').readAsStringSync(),
                )
                as Map<String, Object?>;

        expect(json['joystickBaseDp'], 112);
        expect(json['joystickThumbDp'], 48);
        expect(json['joystickRestOpacity'], 0.4);
        expect(json['restZoneDp'], 128);
        expect(json['holdMilliseconds'], 200);
        expect(json['tapSlopDp'], 8);
        expect(json['runTiltThreshold'], 0.5);
        expect(json['walkTilesPerSecond'], 1.6);
        expect(json['runTilesPerSecond'], 3.5);
        // Walking without energy is 0.6 of walking (spec 010, RF-4).
        expect(json['walkTiredTilesPerSecond'], 0.96);
        expect(
          json['walkTiredTilesPerSecond']! as num,
          closeTo(0.6 * (json['walkTilesPerSecond']! as num), 1e-9),
        );
        expect(json['dogTilesPerSecond'], 4);
        expect(json['dogMinTiles'], 2);
        expect(json['dogMaxTiles'], 3);
      },
    );

    test('the camera rules have the accepted starting values', () {
      final json =
          jsonDecode(File('assets/data/camera_rules.json').readAsStringSync())
              as Map<String, Object?>;

      expect(json['zoom'], 1);
      expect(json['settleSeconds'], 0.3);
      expect(json['centralZoneFraction'], 0.5);
      expect(json['followerWeight'], 0.25);
    });

    test('the action rules have the values of the GDD (section 12)', () {
      final json =
          jsonDecode(File('assets/data/action_rules.json').readAsStringSync())
              as Map<String, Object?>;

      expect(json['reachTiles'], 1.5);
      expect(json['animalReachTiles'], 2);
      expect(json['coneDegrees'], 90);
      expect(json['switchMarginTiles'], 0.25);
      expect(json['minSwitchMilliseconds'], 150);
      expect(json['holeDp'], 96);
      expect(json['buttonDp'], 88);
    });

    test('pubspec declares both folders as assets', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();

      expect(pubspec, contains('- assets/data/\n'));
      expect(pubspec, contains('- assets/data/schemas/\n'));
    });
  });

  group('the check itself', () {
    late Directory copy;

    setUp(() {
      copy = Directory.systemTemp.createTempSync('querencia_data_');
      Directory('${copy.path}/schemas').createSync();
      for (final file in data.listSync().whereType<File>()) {
        file.copySync('${copy.path}/${file.uri.pathSegments.last}');
      }
      for (final file in Directory(
        'assets/data/schemas',
      ).listSync().whereType<File>()) {
        file.copySync('${copy.path}/schemas/${file.uri.pathSegments.last}');
      }
    });

    tearDown(() => copy.deleteSync(recursive: true));

    test('a copy of the real data passes', () {
      expect(checkDesignDataFolder(copy), isEmpty);
    });

    test('a broken file is reported with file, field and reason', () {
      final file = File('${copy.path}/animals.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      final items = json['items']! as List<Object?>;
      (items.first! as Map<String, Object?>)['lifespanDays'] = 'long';
      file.writeAsStringSync(jsonEncode(json));

      final problems = checkDesignDataFolder(copy);

      expect(problems, hasLength(1));
      expect(problems.single, contains('animals.json'));
      expect(problems.single, contains('items[0].lifespanDays'));
      expect(problems.single, contains('must be of type integer'));
    });

    test('a file that is not JSON is reported', () {
      File('${copy.path}/crops.json').writeAsStringSync('{ "items": [');

      final problems = checkDesignDataFolder(copy);

      expect(problems.single, contains('crops.json'));
      expect(problems.single, contains('not valid JSON'));
    });

    test('a data file without schema fails', () {
      File('${copy.path}/schemas/prices.schema.json').deleteSync();

      expect(
        checkDesignDataFolder(copy),
        ['prices.json: there is no schemas/prices.schema.json'],
      );
    });

    test('a schema without data file fails', () {
      File('${copy.path}/quests.json').deleteSync();

      expect(
        checkDesignDataFolder(copy),
        ['schemas/quests.schema.json: there is no quests.json'],
      );
    });

    test('a field that the schema does not know fails', () {
      final file = File('${copy.path}/time_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      json['surprise'] = 1;
      file.writeAsStringSync(jsonEncode(json));

      final problems = checkDesignDataFolder(copy);

      expect(problems.single, contains('time_rules.json'));
      expect(problems.single, contains('surprise'));
      expect(problems.single, contains('is not allowed'));
    });

    test('a map rule that is not positive fails', () {
      final file = File('${copy.path}/map_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      json['renderScale'] = 0;
      file.writeAsStringSync(jsonEncode(json));

      final problems = checkDesignDataFolder(copy);

      expect(problems.single, contains('map_rules.json'));
      expect(problems.single, contains('renderScale'));
    });

    test('a base of the test object that is too big fails', () {
      final file = File('${copy.path}/map_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      json['testObjectBaseTiles'] = 5;
      file.writeAsStringSync(jsonEncode(json));

      expect(
        checkDesignDataFolder(copy).single,
        contains('testObjectBaseTiles'),
      );
    });

    test('a margin of the camera that is not positive fails', () {
      final file = File('${copy.path}/map_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      json['cameraMarginTiles'] = 0;
      file.writeAsStringSync(jsonEncode(json));

      expect(
        checkDesignDataFolder(copy).single,
        contains('cameraMarginTiles'),
      );
    });

    test('a map rule that is missing fails', () {
      final file = File('${copy.path}/map_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>
        ..remove('tileHeight');
      file.writeAsStringSync(jsonEncode(json));

      final problems = checkDesignDataFolder(copy);

      expect(problems.single, contains('tileHeight'));
      expect(problems.single, contains('is required'));
    });

    test('a map rule that the schema does not know fails', () {
      final file = File('${copy.path}/map_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      json['surprise'] = 1;
      file.writeAsStringSync(jsonEncode(json));

      expect(checkDesignDataFolder(copy).single, contains('is not allowed'));
    });

    test('a controls rule that is not positive fails', () {
      final file = File('${copy.path}/controls_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      json['holdMilliseconds'] = 0;
      file.writeAsStringSync(jsonEncode(json));

      final problems = checkDesignDataFolder(copy);

      expect(problems.single, contains('controls_rules.json'));
      expect(problems.single, contains('holdMilliseconds'));
    });

    test('a controls rule that the schema does not know fails', () {
      final file = File('${copy.path}/controls_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      json['surprise'] = 1;
      file.writeAsStringSync(jsonEncode(json));

      expect(checkDesignDataFolder(copy).single, contains('is not allowed'));
    });

    test('a controls rule that is missing fails', () {
      final file = File('${copy.path}/controls_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>
        ..remove('dogMaxTiles');
      file.writeAsStringSync(jsonEncode(json));

      final problems = checkDesignDataFolder(copy);

      expect(problems.single, contains('dogMaxTiles'));
      expect(problems.single, contains('is required'));
    });

    test('a camera weight outside 0 to 1 fails', () {
      final file = File('${copy.path}/camera_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      json['followerWeight'] = 1.5;
      file.writeAsStringSync(jsonEncode(json));

      final problems = checkDesignDataFolder(copy);

      expect(problems.single, contains('camera_rules.json'));
      expect(problems.single, contains('followerWeight'));
    });

    test('a camera rule that the schema does not know fails', () {
      final file = File('${copy.path}/camera_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      json['surprise'] = 1;
      file.writeAsStringSync(jsonEncode(json));

      expect(checkDesignDataFolder(copy).single, contains('is not allowed'));
    });

    test('a time rule that is not positive fails', () {
      final file = File('${copy.path}/time_rules.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      json['stepMinutes'] = 0;
      file.writeAsStringSync(jsonEncode(json));

      expect(
        checkDesignDataFolder(copy).single,
        contains('stepMinutes'),
      );
    });
  });
}
