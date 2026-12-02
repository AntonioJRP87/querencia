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
    test('is version 1', () async {
      expect(db.schemaVersion, 1);

      final row = await db.customSelect('pragma user_version').getSingle();
      expect(row.read<int>('user_version'), 1);
    });

    test('has the three tables', () async {
      final rows = await db
          .customSelect(
            "select name from sqlite_master where type = 'table' "
            "and name not like 'sqlite_%'",
          )
          .get();

      expect(
        {for (final row in rows) row.read<String>('name')},
        {'session_state', 'app_preferences', 'dev_time_state'},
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

  group('schema dump', () {
    test('drift_schemas/drift_schema_v1.json describes the three tables', () {
      final file = File('drift_schemas/drift_schema_v1.json');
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
  });
}
