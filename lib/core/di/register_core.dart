import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/database/database_opener.dart';
import 'package:querencia/core/di/deferred_use_case.dart';
import 'package:querencia/core/di/flavor_extensions_of.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/router/app_router.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/system_game_clock.dart';
import 'package:querencia/core/time/ticker.dart';
import 'package:querencia/features/home_test/presentation/bloc/home_test_bloc.dart';
import 'package:querencia/features/home_test/presentation/pages/home_test_route.dart';
import 'package:querencia/features/session/domain/usecases/has_saved_game.dart';

/// Registers what every part of the app shares: the configuration, the
/// single logger, the clock and the ticker, the database and the router
/// (with the routes and controls the flavor adds).
///
/// The database is not opened here: [DatabaseOpener] opens it when the game
/// starts, and [AppDatabase] can only be used after that. The router is
/// created the first time it is needed, with a check of the saved game that is
/// looked up only when the router asks for it (the database is not open yet).
void registerCore(GetIt container, AppConfig config) {
  container
    ..registerSingleton<AppConfig>(config)
    ..registerLazySingleton<AppLogger>(DeveloperLogger.new)
    ..registerLazySingleton<GameClock>(SystemGameClock.new)
    ..registerLazySingleton<Ticker>(SystemTicker.new)
    ..registerLazySingleton<DatabaseOpener>(
      () => DatabaseOpener(
        directory: getApplicationSupportDirectory,
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<AppDatabase>(
      () => container<DatabaseOpener>().database,
    )
    ..registerLazySingleton<GoRouter>(() {
      // Looked up now, not at registration: the flavor registers its
      // extensions after the core.
      final extensions = flavorExtensionsOf(container);
      return createRouter(
        hasSavedGame: DeferredUseCase(() => container<HasSavedGame>()),
        homeTestBuilder: (context) => HomeTestRoute(
          createBloc: () => container<HomeTestBloc>(),
          debugControlsBuilder: extensions.homeTestControls,
        ),
        extraRoutes: extensions.routes,
      );
    });
}
