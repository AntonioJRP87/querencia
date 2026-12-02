import 'package:get_it/get_it.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/errors/app_logger.dart';

/// Registers what every part of the app shares: the configuration and the
/// single logger.
void registerCore(GetIt container, AppConfig config) {
  container
    ..registerSingleton<AppConfig>(config)
    ..registerLazySingleton<AppLogger>(DeveloperLogger.new);
}
