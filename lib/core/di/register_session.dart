import 'package:get_it/get_it.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/database/database_opener.dart';
import 'package:querencia/core/di/deferred_use_case.dart';
import 'package:querencia/core/di/flavor_extensions_of.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/ticker.dart';
import 'package:querencia/core/time/time_rules.dart';
import 'package:querencia/features/design_data/domain/usecases/validate_design_data.dart';
import 'package:querencia/features/session/data/datasources/time_rules_source.dart';
import 'package:querencia/features/session/data/repositories/session_repository_impl.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';
import 'package:querencia/features/session/domain/usecases/get_session_snapshot.dart';
import 'package:querencia/features/session/domain/usecases/has_saved_game.dart';
import 'package:querencia/features/session/domain/usecases/open_session.dart';
import 'package:querencia/features/session/domain/usecases/save_last_played.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';
import 'package:querencia/features/world_time/domain/usecases/ensure_game_save.dart';

/// Registers the session: the time rules, the repository, the use cases and
/// the blocs that start the game and save it.
///
/// The time rules are loaded asynchronously and `configureDependencies` waits
/// for them, so every use case that needs them can get them at once. The
/// repository needs the open database, so it is only created once the game
/// has started.
void registerSession(GetIt container) {
  container
    ..registerLazySingleton<TimeRulesSource>(
      () => TimeRulesSource(logger: container<AppLogger>()),
    )
    ..registerSingletonAsync<TimeRules>(() async {
      final result = await container<TimeRulesSource>().load();
      return result.match(
        (failure) => throw StateError(
          'The time rules cannot be loaded: ${failure.message}',
        ),
        (rules) => rules,
      );
    })
    ..registerLazySingleton<SessionRepository>(
      () => SessionRepositoryImpl(
        database: container<AppDatabase>(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<OpenSession>(
      () => OpenSession(
        repository: container<SessionRepository>(),
        clock: container<GameClock>(),
        rules: container<TimeRules>(),
        // Every opening makes sure the world has its game save (spec 009).
        ensureGameSave: container<EnsureGameSave>(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<SaveLastPlayed>(
      () => SaveLastPlayed(
        repository: container<SessionRepository>(),
        clock: container<GameClock>(),
      ),
    )
    ..registerLazySingleton<HasSavedGame>(
      () => HasSavedGame(container<SessionRepository>()),
    )
    ..registerLazySingleton<GetSessionSnapshot>(
      () => GetSessionSnapshot(container<SessionRepository>()),
    )
    ..registerFactory<StartupBloc>(
      () => StartupBloc(
        databaseOpener: container<DatabaseOpener>(),
        afterDatabaseOpen: flavorExtensionsOf(container).afterDatabaseOpen,
        validateDesignData: container<ValidateDesignData>(),
        logger: container<AppLogger>(),
        createOpenSession: () => container<OpenSession>(),
      ),
    )
    ..registerFactory<AutosaveBloc>(
      () => AutosaveBloc(
        saveLastPlayed: DeferredUseCase(() => container<SaveLastPlayed>()),
        ticker: container<Ticker>(),
        clock: container<GameClock>(),
        rules: container<TimeRules>(),
        logger: container<AppLogger>(),
      ),
    );
}
