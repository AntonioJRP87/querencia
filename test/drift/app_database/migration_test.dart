import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

/// Migrations of the database, with the schemas dumped in
/// drift_schemas/app_database/ (made by `dart run drift_dev make-migrations`,
/// which also writes the generated/ folder).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // Version 2 only adds tables (spec 009): what the player had in version 1
  // (the session, the language and the dev time) must stay as it was, and
  // the new tables start empty.
  test(
    'migration from v1 to v2 keeps the data and adds empty tables',
    () async {
      final played = DateTime.utc(2026, 12, 1, 18).millisecondsSinceEpoch;
      final oldSessionStateData = <v1.SessionStateData>[
        v1.SessionStateData(
          id: 1,
          lastPlayedAt: played,
          gameCreatedAt: played - 86400000,
        ),
      ];
      final expectedNewSessionStateData = <v2.SessionStateData>[
        v2.SessionStateData(
          id: 1,
          lastPlayedAt: played,
          gameCreatedAt: played - 86400000,
        ),
      ];

      const oldAppPreferencesData = <v1.AppPreferencesData>[
        v1.AppPreferencesData(id: 1, languageCode: 'en'),
      ];
      const expectedNewAppPreferencesData = <v2.AppPreferencesData>[
        v2.AppPreferencesData(id: 1, languageCode: 'en'),
      ];

      const oldDevTimeStateData = <v1.DevTimeStateData>[
        v1.DevTimeStateData(id: 1, speed: 1440, offsetMillis: 3600000),
      ];
      const expectedNewDevTimeStateData = <v2.DevTimeStateData>[
        v2.DevTimeStateData(id: 1, speed: 1440, offsetMillis: 3600000),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 1,
        newVersion: 2,
        createOld: v1.DatabaseAtV1.new,
        createNew: v2.DatabaseAtV2.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch
            ..insertAll(oldDb.sessionState, oldSessionStateData)
            ..insertAll(oldDb.appPreferences, oldAppPreferencesData)
            ..insertAll(oldDb.devTimeState, oldDevTimeStateData);
        },
        validateItems: (newDb) async {
          expect(
            await newDb.select(newDb.sessionState).get(),
            expectedNewSessionStateData,
          );
          expect(
            await newDb.select(newDb.appPreferences).get(),
            expectedNewAppPreferencesData,
          );
          expect(
            await newDb.select(newDb.devTimeState).get(),
            expectedNewDevTimeStateData,
          );
          expect(await newDb.select(newDb.gameSave).get(), isEmpty);
          expect(await newDb.select(newDb.worldPreferences).get(), isEmpty);
          expect(await newDb.select(newDb.weatherDays).get(), isEmpty);
        },
      );
    },
  );
}
