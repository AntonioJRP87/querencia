import 'package:get_it/get_it.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/time_rules.dart';
import 'package:querencia/features/world_time/data/datasources/device_region_source.dart';
import 'package:querencia/features/world_time/data/datasources/secure_seed_source.dart';
import 'package:querencia/features/world_time/data/datasources/world_time_rules_source.dart';
import 'package:querencia/features/world_time/data/repositories/world_time_repository_impl.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_defaults.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/repositories/device_sources.dart';
import 'package:querencia/features/world_time/domain/repositories/world_time_repository.dart';
import 'package:querencia/features/world_time/domain/usecases/ensure_game_save.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/get_weather_day.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_rules.dart';
import 'package:querencia/features/world_time/domain/usecases/load_world_time_setup.dart';
import 'package:querencia/features/world_time/domain/usecases/save_hemisphere_preference.dart';
import 'package:querencia/features/world_time/presentation/world_time_inputs_loader.dart';

/// Registers the world time (spec 009): seasons, hemisphere, light and
/// weather. In both flavors: the game save is created in prod too.
///
/// The rules of `world_time.json` are loaded asynchronously and
/// `configureDependencies` waits for them; they never fail (each wrong part
/// goes by default and is logged, and so does anything unexpected: see
/// [loadWorldTimeRulesOrDefaults]). The repository only asks for the
/// database when it reads or writes, so loading the rules does not need it.
void registerWorldTime(GetIt container) {
  container
    ..registerLazySingleton<WorldTimeRulesSource>(WorldTimeRulesSource.new)
    ..registerLazySingleton<RegionSource>(DeviceRegionSource.new)
    ..registerLazySingleton<SeedSource>(SecureSeedSource.new)
    ..registerLazySingleton<WorldTimeRepository>(
      () => WorldTimeRepositoryImpl(
        database: () => container<AppDatabase>(),
        logger: container<AppLogger>(),
        rulesSource: container<WorldTimeRulesSource>(),
      ),
    )
    ..registerLazySingleton<LoadWorldTimeRules>(
      () => LoadWorldTimeRules(
        repository: container<WorldTimeRepository>(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerSingletonAsync<WorldTimeRules>(
      () => loadWorldTimeRulesOrDefaults(
        container.get<LoadWorldTimeRules>,
        container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<EnsureGameSave>(
      () => EnsureGameSave(
        repository: container<WorldTimeRepository>(),
        clock: container<GameClock>(),
        seeds: container<SeedSource>(),
      ),
    )
    ..registerLazySingleton<GetHemisphere>(
      () => GetHemisphere(
        repository: container<WorldTimeRepository>(),
        regionSource: container<RegionSource>(),
        rules: container<WorldTimeRules>().seasons,
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<SaveHemispherePreference>(
      () => SaveHemispherePreference(
        repository: container<WorldTimeRepository>(),
      ),
    )
    ..registerLazySingleton<GetWeatherDay>(
      () => GetWeatherDay(
        repository: container<WorldTimeRepository>(),
        clock: container<GameClock>(),
        rules: container<WorldTimeRules>(),
        timeRules: container<TimeRules>(),
        getHemisphere: container<GetHemisphere>(),
      ),
    )
    ..registerLazySingleton<GetDisplayedWeatherDays>(
      () => GetDisplayedWeatherDays(
        getWeatherDay: container<GetWeatherDay>(),
        repository: container<WorldTimeRepository>(),
        rules: container<WorldTimeRules>(),
        clock: container<GameClock>(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<LoadWorldTimeSetup>(
      () => LoadWorldTimeSetup(
        rules: container<WorldTimeRules>(),
        getHemisphere: container<GetHemisphere>(),
        repository: container<WorldTimeRepository>(),
        getDisplayedWeatherDays: container<GetDisplayedWeatherDays>(),
        clock: container<GameClock>(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<WorldTimeInputsLoader>(
      () => WorldTimeInputsLoader(
        loadSetup: container<LoadWorldTimeSetup>(),
        clock: container<GameClock>(),
        getDisplayedWeatherDays: container<GetDisplayedWeatherDays>(),
        logger: container<AppLogger>(),
      ),
    );
}

/// The rules of the world time, or the rules by default if anything goes
/// wrong while they load, even what should not happen (spec 009, RF-43):
/// the app always starts, without light or weather at worst. What went
/// wrong is logged.
///
/// [loadRules] gives the use case lazily, so an error while making it is
/// caught too.
Future<WorldTimeRules> loadWorldTimeRulesOrDefaults(
  LoadWorldTimeRules Function() loadRules,
  AppLogger logger,
) async {
  try {
    final result = await loadRules()(const NoParams());
    return result.match((failure) {
      logger.error(
        'The world time rules go by default: ${failure.message}',
        error: failure.cause,
      );
      return WorldTimeDefaults.rules;
    }, (rules) => rules);
    // Anything at all: the start of the app must not wait forever.
    // ignore: avoid_catches_without_on_clauses
  } catch (error, stackTrace) {
    logger.error(
      'The world time rules go by default after an unexpected error',
      error: error,
      stackTrace: stackTrace,
    );
    return WorldTimeDefaults.rules;
  }
}
