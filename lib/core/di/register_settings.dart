import 'dart:ui';

import 'package:get_it/get_it.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/di/deferred_use_case.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:querencia/features/settings/domain/repositories/settings_repository.dart';
import 'package:querencia/features/settings/domain/usecases/get_language.dart';
import 'package:querencia/features/settings/domain/usecases/save_language.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';

/// Registers the settings: the repository, the use cases and the bloc that
/// decides the language.
///
/// Like the session, the repository is only created once the database is
/// open.
void registerSettings(GetIt container) {
  container
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(
        database: container<AppDatabase>(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<GetLanguage>(
      () => GetLanguage(container<SettingsRepository>()),
    )
    ..registerLazySingleton<SaveLanguage>(
      () => SaveLanguage(container<SettingsRepository>()),
    )
    ..registerFactory<LocaleBloc>(
      () => LocaleBloc(
        getLanguage: DeferredUseCase(() => container<GetLanguage>()),
        saveLanguage: DeferredUseCase(() => container<SaveLanguage>()),
        logger: container<AppLogger>(),
        deviceLocale: () => PlatformDispatcher.instance.locale,
      ),
    );
}
