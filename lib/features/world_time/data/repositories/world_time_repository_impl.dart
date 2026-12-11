import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/guard.dart';
import 'package:querencia/features/world_time/data/datasources/world_time_rules_source.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules_read.dart';
import 'package:querencia/features/world_time/domain/repositories/world_time_repository.dart';

/// [WorldTimeRepository] on top of `world_time.json` and the local database.
///
/// Dates are stored as UTC milliseconds and read back as local time, as in
/// spec 001b. The tables of a single row are written with id 1.
///
/// The database is only asked for when something is stored or read, so the
/// rules can be loaded before the database is open (the startup waits for
/// them, as for the time rules).
class WorldTimeRepositoryImpl implements WorldTimeRepository {
  /// Creates the repository; [database] gives the open database.
  WorldTimeRepositoryImpl({
    required AppDatabase Function() database,
    required this._logger,
    required this._rulesSource,
  }) : _openDatabase = database;

  /// Id of the single row (SQLite ignores the default of an integer primary
  /// key when it is omitted).
  static const int _singleRow = 1;

  final AppDatabase Function() _openDatabase;
  AppDatabase get _database => _openDatabase();
  final AppLogger _logger;
  final WorldTimeRulesSource _rulesSource;

  Future<Either<Failure, T>> _guarded<T>(
    Future<T> Function() body,
    String message,
  ) => guard(
    body,
    logger: _logger,
    onError: (error, stackTrace) => StorageFailure(message, cause: error),
  );

  @override
  Future<WorldTimeRulesRead> loadRules() => _rulesSource.load();

  @override
  Future<Either<Failure, GameSave?>> getGameSave() => _guarded(() async {
    final row = await _database.select(_database.gameSave).getSingleOrNull();
    return row == null ? null : _gameSave(row);
  }, 'The game save cannot be read');

  @override
  Future<Either<Failure, GameSave>> createGameSave(GameSave save) =>
      _guarded(() async {
        await _database
            .into(_database.gameSave)
            .insert(
              GameSaveCompanion.insert(
                id: const Value(_singleRow),
                seed: save.seed,
                createdAt: save.createdAt.toUtc().millisecondsSinceEpoch,
              ),
              mode: InsertMode.insertOrIgnore,
            );
        return _gameSave(
          await _database.select(_database.gameSave).getSingle(),
        );
      }, 'The game save cannot be created');

  GameSave _gameSave(GameSaveRow row) => GameSave(
    seed: row.seed,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
  );

  @override
  Future<Either<Failure, HemispherePreference>> getHemispherePreference() =>
      _guarded(() async {
        final row = await _database
            .select(_database.worldPreferences)
            .getSingleOrNull();
        return switch (row?.hemisphere) {
          null => HemispherePreference.automatic,
          'north' => HemispherePreference.north,
          'south' => HemispherePreference.south,
          final other => throw FormatException(
            'Unknown hemisphere preference: $other',
          ),
        };
      }, 'The hemisphere preference cannot be read');

  @override
  Future<Either<Failure, Unit>> saveHemispherePreference(
    HemispherePreference preference,
  ) => _guarded(() async {
    final update = WorldPreferencesCompanion(
      id: const Value(_singleRow),
      hemisphere: Value(switch (preference) {
        HemispherePreference.automatic => null,
        HemispherePreference.north => 'north',
        HemispherePreference.south => 'south',
      }),
    );
    await _database
        .into(_database.worldPreferences)
        .insert(update, onConflict: DoUpdate((_) => update));
    return unit;
  }, 'The hemisphere preference cannot be saved');

  @override
  Future<Either<Failure, WeatherDay?>> getWeatherDay(LocalDate date) =>
      _guarded(
        () => _readDay(date),
        'The weather day $date cannot be read',
      );

  @override
  Future<Either<Failure, WeatherDay>> saveWeatherDay(WeatherDay day) =>
      _guarded(() async {
        await _database
            .into(_database.weatherDays)
            .insert(
              WeatherDaysCompanion.insert(
                dayNumber: Value(day.date.dayNumber),
                season: day.season.name,
                morning: day.morning.name,
                afternoon: Value(day.afternoon?.name),
                changeMinute: Value(day.changeMinute),
              ),
              mode: InsertMode.insertOrIgnore,
            );
        return (await _readDay(day.date))!;
      }, 'The weather day ${day.date} cannot be saved');

  @override
  Future<Either<Failure, int>> pruneWeatherDaysBefore(LocalDate firstKept) =>
      _guarded(
        () =>
            (_database.delete(_database.weatherDays)..where(
                  (t) => t.dayNumber.isSmallerThanValue(firstKept.dayNumber),
                ))
                .go(),
        'The weather days before $firstKept cannot be removed',
      );

  /// The stored day of [date]; a name that is not known throws, so it
  /// becomes a failure.
  Future<WeatherDay?> _readDay(LocalDate date) async {
    final row = await (_database.select(
      _database.weatherDays,
    )..where((t) => t.dayNumber.equals(date.dayNumber))).getSingleOrNull();
    if (row == null) return null;
    final afternoon = row.afternoon;
    return WeatherDay(
      date: LocalDate.fromDayNumber(row.dayNumber),
      season: Season.values.byName(row.season),
      morning: Weather.values.byName(row.morning),
      afternoon: afternoon == null ? null : Weather.values.byName(afternoon),
      changeMinute: row.changeMinute,
    );
  }
}
