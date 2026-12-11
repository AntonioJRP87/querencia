import 'package:drift/drift.dart';
import 'package:querencia/core/database/app_database.steps.dart';
import 'package:querencia/core/database/tables.dart';

part 'app_database.g.dart';

/// The database file cannot be migrated to the schema of this version.
class SchemaMigrationException implements Exception {
  /// Creates the exception for a migration from [from] to [to].
  const SchemaMigrationException({required this.from, required this.to});

  /// Schema version found in the file.
  final int from;

  /// Schema version this app needs.
  final int to;

  @override
  String toString() => 'No migration from schema $from to schema $to';
}

/// The local database of the game.
///
/// Everything the player owns is stored here, on the device. The schema is
/// versioned: [schemaVersion] goes up with every change and the old data is
/// migrated, never dropped.
@DriftDatabase(
  tables: [
    SessionState,
    AppPreferences,
    DevTimeState,
    GameSave,
    WorldPreferences,
    WeatherDays,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Creates the database on top of the query executor [e].
  AppDatabase(super.e);

  @override
  // 2: the game save, the hemisphere and the weather days (spec 009).
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    // One step per version, from the dumps in drift_schemas/app_database/
    // (`dart run drift_dev make-migrations`). Drift also calls it when the
    // file is newer than the app (from > to): that cannot be migrated.
    onUpgrade: (migrator, from, to) async {
      if (from > to) throw SchemaMigrationException(from: from, to: to);
      await _steps(migrator, from, to);
    },
  );

  static final OnUpgrade _steps = stepByStep(
    // 2: the game save, the hemisphere and the weather days (spec 009).
    from1To2: (migrator, schema) async {
      await migrator.createTable(schema.gameSave);
      await migrator.createTable(schema.worldPreferences);
      await migrator.createTable(schema.weatherDays);
    },
  );
}
