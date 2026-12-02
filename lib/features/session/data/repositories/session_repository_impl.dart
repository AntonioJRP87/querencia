import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/guard.dart';
import 'package:querencia/features/session/domain/entities/dev_time_state.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';

/// [SessionRepository] that keeps its data in the local database.
///
/// Dates are stored as UTC milliseconds and read back as local time. Each
/// table has a single row, created the first time something is saved.
class SessionRepositoryImpl implements SessionRepository {
  /// Creates the repository on top of [_database].
  const SessionRepositoryImpl({
    required this._database,
    required this._logger,
  });

  /// Every table has one row with this id. It is written explicitly because
  /// SQLite ignores the default of an integer primary key: without it a second
  /// insert would get the next number and break the single row rule.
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
  Future<Either<Failure, SessionSnapshot>> getSnapshot() => _guarded(() async {
    final row = await _database
        .select(_database.sessionState)
        .getSingleOrNull();
    if (row == null) return const SessionSnapshot.empty();

    final lastPlayed = row.lastPlayedAt;
    return SessionSnapshot(
      lastPlayedAt: lastPlayed == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(lastPlayed),
      hasSavedGame: row.gameCreatedAt != null,
    );
  }, 'The session state cannot be read');

  @override
  Future<Either<Failure, Unit>> saveLastPlayedAt(DateTime time) =>
      _guarded(() async {
        final update = SessionStateCompanion(
          id: const Value(_singleRow),
          lastPlayedAt: Value(time.toUtc().millisecondsSinceEpoch),
        );
        await _database
            .into(_database.sessionState)
            .insert(update, onConflict: DoUpdate((_) => update));
        return unit;
      }, 'The last played time cannot be saved');

  @override
  Future<Either<Failure, DevTimeState>> getDevTimeState() => _guarded(() async {
    final row = await _database
        .select(_database.devTimeState)
        .getSingleOrNull();
    if (row == null) return const DevTimeState.normal();

    return DevTimeState(
      speed: row.speed,
      offset: Duration(milliseconds: row.offsetMillis),
    );
  }, 'The dev time state cannot be read');

  @override
  Future<Either<Failure, Unit>> saveDevTimeState(DevTimeState state) =>
      _guarded(() async {
        final update = DevTimeStateCompanion(
          id: const Value(_singleRow),
          speed: Value(state.speed),
          offsetMillis: Value(state.offset.inMilliseconds),
        );
        await _database
            .into(_database.devTimeState)
            .insert(update, onConflict: DoUpdate((_) => update));
        return unit;
      }, 'The dev time state cannot be saved');
}
