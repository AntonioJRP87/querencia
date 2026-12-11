import 'package:get_it/get_it.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/map/data/datasources/asset_map_source.dart';
import 'package:querencia/features/map/data/datasources/map_document_parser.dart';
import 'package:querencia/features/map/data/datasources/map_rules_source.dart';
import 'package:querencia/features/map/data/repositories/map_repository_impl.dart';
import 'package:querencia/features/map/domain/repositories/map_repository.dart';
import 'package:querencia/features/map/domain/usecases/load_map.dart';
import 'package:querencia/features/map/presentation/bloc/map_test_bloc.dart';
import 'package:querencia/features/world_time/presentation/world_time_inputs_loader.dart';

/// Registers the test map: the sources, the repository and the use case, as
/// lazy singletons, and the bloc of its screen, which is a new one each time.
///
/// None of them needs the database. Only `registerDebugTools` calls this, so
/// the prod app does not contain any of the map yet.
void registerMapTest(GetIt container) {
  container
    ..registerLazySingleton<MapRulesSource>(MapRulesSource.new)
    ..registerLazySingleton<AssetMapSource>(AssetMapSource.new)
    ..registerLazySingleton<MapRepository>(
      () => MapRepositoryImpl(
        rulesSource: container<MapRulesSource>(),
        mapSource: container<AssetMapSource>(),
        parser: const MapDocumentParser(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<LoadMap>(() => LoadMap(container<MapRepository>()))
    ..registerFactory<MapTestBloc>(
      () => MapTestBloc(
        loadMap: container<LoadMap>(),
        logger: container<AppLogger>(),
        loadWorldTime: container<WorldTimeInputsLoader>(),
      ),
    );
}
