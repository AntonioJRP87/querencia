import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/app/app.dart';
import 'package:querencia/core/app/configuration_error_app.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/di/flavor_extensions_of.dart';
import 'package:querencia/core/di/injection_container.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';

const List<DeviceOrientation> _landscapeOnly = [
  DeviceOrientation.landscapeLeft,
  DeviceOrientation.landscapeRight,
];

/// Starts the app: locks the screen to landscape, registers the
/// dependencies, sends uncaught errors to the logger and runs the [App] with
/// the language, startup and autosave blocs, starting the game.
///
/// If the dependencies cannot be set up (a design data file that is not valid,
/// for instance) it logs the error and shows a [ConfigurationErrorApp] instead
/// of a blank screen.
///
/// Each flavor entry point calls this with its own [config] and, if it needs
/// them, [extra] registrations.
Future<void> bootstrap(
  AppConfig config, {
  List<Registration> extra = const [],
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(_landscapeOnly);
  try {
    await configureDependencies(config, extra: extra);
  } on Object catch (error, stackTrace) {
    // For example a time_rules.json that is not valid: tell the player (or, in
    // dev, the team) instead of leaving a blank screen.
    (getIt.isRegistered<AppLogger>() ? getIt<AppLogger>() : DeveloperLogger())
        .error(
          'The app cannot be set up',
          error: error,
          stackTrace: stackTrace,
        );
    runApp(
      ConfigurationErrorApp(details: config.isDev ? ['$error'] : const []),
    );
    return;
  }
  installErrorHandlers(getIt<AppLogger>());
  runApp(
    App(
      router: getIt<GoRouter>(),
      localeBloc: getIt<LocaleBloc>(),
      startupBloc: getIt<StartupBloc>()..add(const StartupRequested()),
      autosaveBloc: getIt<AutosaveBloc>(),
      showTechnicalDetails: config.isDev,
      aboveRouter: flavorExtensionsOf(getIt).aboveRouter,
    ),
  );
}

/// Sends framework errors and uncaught asynchronous errors to [logger].
void installErrorHandlers(AppLogger logger) {
  FlutterError.onError = (details) {
    logger.error(
      details.exceptionAsString(),
      error: details.exception,
      stackTrace: details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error(error.toString(), error: error, stackTrace: stackTrace);
    return true;
  };
}
