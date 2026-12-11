import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules_read.dart';

/// Where the world keeps its rules, its game save, the hemisphere chosen
/// and the weather days already resolved (spec 009).
abstract interface class WorldTimeRepository {
  /// The rules of `world_time.json`, each wrong part by default, with the
  /// problems found. It never fails (RF-43).
  Future<WorldTimeRulesRead> loadRules();

  /// The game save, or `null` if there is none yet.
  Future<Either<Failure, GameSave?>> getGameSave();

  /// Stores [save] if there is no game save yet, and gives the one stored:
  /// the one that already was, if any.
  Future<Either<Failure, GameSave>> createGameSave(GameSave save);

  /// The hemisphere chosen; automatic if nothing was chosen. An unknown
  /// stored value is a failure (RF-9).
  Future<Either<Failure, HemispherePreference>> getHemispherePreference();

  /// Stores the hemisphere chosen.
  Future<Either<Failure, Unit>> saveHemispherePreference(
    HemispherePreference preference,
  );

  /// The resolved weather day of [date], or `null` if it is not resolved.
  Future<Either<Failure, WeatherDay?>> getWeatherDay(LocalDate date);

  /// Stores [day] as resolved, unless its date already was: a resolved day
  /// never changes (RF-24). Gives the day stored.
  Future<Either<Failure, WeatherDay>> saveWeatherDay(WeatherDay day);

  /// Removes the resolved days before [firstKept] (RF-25) and gives how
  /// many were removed.
  Future<Either<Failure, int>> pruneWeatherDaysBefore(LocalDate firstKept);
}
