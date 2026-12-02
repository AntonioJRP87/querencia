import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/router/app_router.dart';

/// Registers what every part of the app shares: the configuration, the
/// single logger and the router.
void registerCore(GetIt container, AppConfig config) {
  container
    ..registerSingleton<AppConfig>(config)
    ..registerLazySingleton<AppLogger>(DeveloperLogger.new)
    ..registerLazySingleton<GoRouter>(createRouter);
}
