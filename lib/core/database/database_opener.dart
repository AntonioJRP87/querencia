import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/guard.dart';

/// Opens the local database of the game without ever putting the player's
/// data at risk.
///
/// If the file cannot be read, or belongs to a newer version of the game, the
/// opener reports a failure and leaves the file exactly as it was: it never
/// deletes it, renames it or creates a new database over it.
class DatabaseOpener {
  /// Creates an opener.
  ///
  /// `directory` gives the folder where the database file lives and
  /// [executorFor] builds the connection to that file (a plain native
  /// connection by default).
  DatabaseOpener({
    required this._directory,
    required this._logger,
    QueryExecutor Function(File file)? executorFor,
    this.fileName = 'querencia.sqlite',
  }) : _executorFor = executorFor ?? NativeDatabase.new;

  /// Name of the database file.
  final String fileName;

  final Future<Directory> Function() _directory;
  final AppLogger _logger;
  final QueryExecutor Function(File file) _executorFor;
  AppDatabase? _database;

  /// The open database.
  ///
  /// Throws a [StateError] if [open] has not succeeded yet.
  AppDatabase get database =>
      _database ?? (throw StateError('The database is not open'));

  /// Opens (or creates) the database and checks that it can be read and
  /// migrated.
  ///
  /// Returns the same database if it is already open. On failure the error is
  /// logged and a failure is returned: [MigrationFailure] for a file made by a
  /// newer version of the game and [StorageFailure] for anything else.
  Future<Either<Failure, AppDatabase>> open() {
    final existing = _database;
    if (existing != null) return Future.value(right(existing));

    return guard(
      () async {
        final folder = await _directory();
        final database = AppDatabase(
          _executorFor(File('${folder.path}/$fileName')),
        );
        try {
          // The first query opens the file and runs the migration.
          await database.customSelect('select 1').get();
        } on Object {
          await _closeQuietly(database);
          rethrow;
        }
        return _database = database;
      },
      logger: _logger,
      onError: (error, stackTrace) => error is SchemaMigrationException
          ? MigrationFailure(
              'The database was made by a newer version of the game',
              cause: error,
            )
          : StorageFailure('The database cannot be opened', cause: error),
    );
  }

  Future<void> _closeQuietly(AppDatabase database) async {
    try {
      await database.close();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'The database could not be closed after a failure',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
