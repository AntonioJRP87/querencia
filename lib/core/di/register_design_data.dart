import 'package:get_it/get_it.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/design_data/data/datasources/asset_design_data_source.dart';
import 'package:querencia/features/design_data/data/repositories/design_data_repository_impl.dart';
import 'package:querencia/features/design_data/domain/repositories/design_data_repository.dart';
import 'package:querencia/features/design_data/domain/usecases/validate_design_data.dart';

/// Registers the design data: the source, the repository and the use case
/// that checks every file against its schema.
///
/// None of them needs the database, so they can be used before it is open.
void registerDesignData(GetIt container) {
  container
    ..registerLazySingleton<AssetDesignDataSource>(AssetDesignDataSource.new)
    ..registerLazySingleton<DesignDataRepository>(
      () => DesignDataRepositoryImpl(
        source: container<AssetDesignDataSource>(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<ValidateDesignData>(
      () => ValidateDesignData(container<DesignDataRepository>()),
    );
}
