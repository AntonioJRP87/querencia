import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<List<String>> columnsOf(String table) async {
    final rows = await db.customSelect('pragma table_info($table)').get();
    return [for (final row in rows) row.read<String>('name')];
  }

  group('schema', () {
    test('is version 2', () async {
      expect(db.schemaVersion, 2);

      final row = await db.customSelect('pragma user_version').getSingle();
      expect(row.read<int>('user_version'), 2);
    });

    test('has the six tables', () async {
      final rows = await db
          .customSelect(
            "select name from sqlite_master where type = 'table' "
            "and name not like 'sqlite_%'",
          )
          .get();

      expect(
        {for (final row in rows) row.read<String>('name')},
        {
          'session_state',
          'app_preferences',
          'dev_time_state',
          'game_save',
          'world_preferences',
          'weather_days',
        },
      );
    });

    test(
      'session_state keeps the last played time and the game creation',
      () async {
        expect(
          await columnsOf('session_state'),
          ['id', 'last_played_at', 'game_created_at'],
        );
      },
    );

    test('app_preferences keeps the language choice', () async {
      expect(await columnsOf('app_preferences'), ['id', 'language_code']);
    });

    test('dev_time_state keeps the speed and the time offset', () async {
      expect(
        await columnsOf('dev_time_state'),
        ['id', 'speed', 'offset_millis'],
      );
    });

    test('game_save keeps the seed and the creation of the game (spec '
        '009)', () async {
      expect(await columnsOf('game_save'), ['id', 'seed', 'created_at']);
    });

    test('world_preferences keeps the hemisphere chosen (spec 009)', () async {
      expect(await columnsOf('world_preferences'), ['id', 'hemisphere']);
    });

    test('weather_days keeps each resolved weather day (spec 009)', () async {
      expect(await columnsOf('weather_days'), [
        'day_number',
        'season',
        'morning',
        'afternoon',
        'change_minute',
      ]);
    });
  });

  group('default values', () {
    test('a session_state row starts empty: never played, no game', () async {
      await db.into(db.sessionState).insert(const SessionStateCompanion());

      final row = await db.select(db.sessionState).getSingle();
      expect(row.id, 1);
      expect(row.lastPlayedAt, isNull);
      expect(row.gameCreatedAt, isNull);
    });

    test('an app_preferences row starts without a language choice', () async {
      await db.into(db.appPreferences).insert(const AppPreferencesCompanion());

      final row = await db.select(db.appPreferences).getSingle();
      expect(row.id, 1);
      expect(row.languageCode, isNull);
    });

    test(
      'a dev_time_state row starts at normal speed with no offset',
      () async {
        await db.into(db.devTimeState).insert(const DevTimeStateCompanion());

        final row = await db.select(db.devTimeState).getSingle();
        expect(row.id, 1);
        expect(row.speed, 1);
        expect(row.offsetMillis, 0);
      },
    );
  });

  group('one row per table', () {
    test('session_state does not accept a second row', () async {
      await db.into(db.sessionState).insert(const SessionStateCompanion());

      await expectLater(
        db.into(db.sessionState).insert(const SessionStateCompanion()),
        throwsException,
      );
      await expectLater(
        db
            .into(db.sessionState)
            .insert(const SessionStateCompanion(id: Value(2))),
        throwsException,
      );
    });

    test('app_preferences does not accept an id other than 1', () async {
      await expectLater(
        db
            .into(db.appPreferences)
            .insert(const AppPreferencesCompanion(id: Value(2))),
        throwsException,
      );
    });

    test('dev_time_state does not accept an id other than 1', () async {
      await expectLater(
        db
            .into(db.devTimeState)
            .insert(const DevTimeStateCompanion(id: Value(7))),
        throwsException,
      );
    });

    test('game_save does not accept an id other than 1', () async {
      await expectLater(
        db
            .into(db.gameSave)
            .insert(
              GameSaveCompanion.insert(
                id: const Value(2),
                seed: 1,
                createdAt: 0,
              ),
            ),
        throwsException,
      );
    });

    test('world_preferences does not accept an id other than 1', () async {
      await expectLater(
        db
            .into(db.worldPreferences)
            .insert(const WorldPreferencesCompanion(id: Value(3))),
        throwsException,
      );
    });
  });

  group('stored values', () {
    test('keep what is written, with dates as milliseconds', () async {
      final played = DateTime.utc(2026, 3, 10, 12).millisecondsSinceEpoch;
      await db
          .into(db.sessionState)
          .insert(
            SessionStateCompanion.insert(
              lastPlayedAt: Value(played),
              gameCreatedAt: Value(played - 1000),
            ),
          );
      await db
          .into(db.appPreferences)
          .insert(
            AppPreferencesCompanion.insert(languageCode: const Value('es')),
          );

      final session = await db.select(db.sessionState).getSingle();
      final prefs = await db.select(db.appPreferences).getSingle();

      expect(session.lastPlayedAt, played);
      expect(session.gameCreatedAt, played - 1000);
      expect(prefs.languageCode, 'es');
    });
  });

  group('stored values of spec 009', () {
    test('game_save keeps a seed of 32 bits and the creation', () async {
      final created = DateTime.utc(2027, 1, 5, 9).millisecondsSinceEpoch;
      await db
          .into(db.gameSave)
          .insert(
            GameSaveCompanion.insert(
              id: const Value(1),
              seed: 0xFFFFFFFF,
              createdAt: created,
            ),
          );

      final row = await db.select(db.gameSave).getSingle();
      expect(row.seed, 0xFFFFFFFF);
      expect(row.createdAt, created);
    });

    test('a world_preferences row starts automatic (null)', () async {
      await db
          .into(db.worldPreferences)
          .insert(const WorldPreferencesCompanion(id: Value(1)));

      final row = await db.select(db.worldPreferences).getSingle();
      expect(row.hemisphere, isNull);
    });

    test('weather_days keeps a day with and without a change, by its '
        'number', () async {
      await db
          .into(db.weatherDays)
          .insert(
            WeatherDaysCompanion.insert(
              dayNumber: const Value(20820),
              season: 'spring',
              morning: 'sunny',
              afternoon: const Value('rain'),
              changeMinute: const Value(840),
            ),
          );
      await db
          .into(db.weatherDays)
          .insert(
            WeatherDaysCompanion.insert(
              dayNumber: const Value(20821),
              season: 'spring',
              morning: 'fog',
            ),
          );

      final rows = await (db.select(
        db.weatherDays,
      )..orderBy([(t) => OrderingTerm.asc(t.dayNumber)])).get();
      expect(rows.map((row) => row.dayNumber), [20820, 20821]);
      expect(rows.first.afternoon, 'rain');
      expect(rows.first.changeMinute, 840);
      expect(rows.last.afternoon, isNull);
      expect(rows.last.changeMinute, isNull);

      await expectLater(
        db
            .into(db.weatherDays)
            .insert(
              WeatherDaysCompanion.insert(
                dayNumber: const Value(20820),
                season: 'spring',
                morning: 'cloudy',
              ),
            ),
        throwsException,
      );
    });
  });

  group('schema dump', () {
    test('drift_schemas/app_database/drift_schema_v1.json describes the '
        'three tables of version 1', () {
      final file = File('drift_schemas/app_database/drift_schema_v1.json');
      expect(file.existsSync(), isTrue, reason: 'run drift_dev schema dump');

      final dump = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final entities = (dump['entities'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final names = [
        for (final entity in entities)
          (entity['data'] as Map<String, dynamic>)['name'] as String? ?? '',
      ];

      expect(
        names,
        containsAll(['session_state', 'app_preferences', 'dev_time_state']),
      );
    });

    test('drift_schemas/app_database/drift_schema_v2.json adds the tables '
        'of spec 009', () {
      final file = File('drift_schemas/app_database/drift_schema_v2.json');
      expect(
        file.existsSync(),
        isTrue,
        reason: 'run dart run drift_dev make-migrations',
      );

      final dump = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final entities = (dump['entities'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final names = [
        for (final entity in entities)
          (entity['data'] as Map<String, dynamic>)['name'] as String? ?? '',
      ];

      expect(names, [
        'session_state',
        'app_preferences',
        'dev_time_state',
        'game_save',
        'world_preferences',
        'weather_days',
      ]);
    });

    test('the dump of version 1 is no longer at the old path', () {
      expect(File('drift_schemas/drift_schema_v1.json').existsSync(), isFalse);
    });
  });
}
