import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/guard.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';
import 'package:querencia/features/settings/domain/repositories/settings_repository.dart';

/// [SettingsRepository] that keeps the choices in the local database.
///
/// The table has a single row, written with an explicit id because SQLite
/// ignores the default of an integer primary key.
class SettingsRepositoryImpl implements SettingsRepository {
  /// Creates the repository on top of [_database].
  const SettingsRepositoryImpl({
    required this._database,
    required this._logger,
  });

  static const int _singleRow = 1;

  final AppDatabase _database;
  final AppLogger _logger;

  Future<Either<Failure, T>> _guarded<T>(
    Future<T> Function() body,
    String message,
  ) => guard(
    body,
    logger: _logger,
    onError: (error, stackTrace) => StorageFailure(message, cause: error),
  );

  @override
  Future<Either<Failure, AppLanguage?>> getLanguage() => _guarded(() async {
    final row = await _database
        .select(_database.appPreferences)
        .getSingleOrNull();
    return AppLanguage.fromCode(row?.languageCode);
  }, 'The language choice cannot be read');

  @override
  Future<Either<Failure, Unit>> saveLanguage(AppLanguage language) =>
      _guarded(() async {
        final update = AppPreferencesCompanion(
          id: const Value(_singleRow),
          languageCode: Value(language.code),
        );
        await _database
            .into(_database.appPreferences)
            .insert(update, onConflict: DoUpdate((_) => update));
        return unit;
      }, 'The language choice cannot be saved');
}
