import 'package:drift/drift.dart';
import 'package:querencia/core/database/tables.dart';

part 'app_database.g.dart';

/// The local database of the game.
///
/// Everything the player owns is stored here, on the device. The schema is
/// versioned: [schemaVersion] goes up with every change and the old data is
/// migrated, never dropped.
@DriftDatabase(tables: [SessionState, AppPreferences, DevTimeState])
class AppDatabase extends _$AppDatabase {
  /// Creates the database on top of the query executor [e].
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    // Version 1 is the first one, so there is nothing to migrate from yet. The
    // first schema change adds `drift_dev schema steps` and `stepByStep` here.
    onUpgrade: (migrator, from, to) async {
      throw StateError('No migration from schema $from to $to');
    },
  );
}
