import 'package:get_it/get_it.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/animal_art/data/datasources/animal_art_source.dart';
import 'package:querencia/features/animal_art/data/datasources/animal_catalog_source.dart';
import 'package:querencia/features/animal_art/data/repositories/animal_art_repository_impl.dart';
import 'package:querencia/features/animal_art/domain/repositories/animal_art_repository.dart';
import 'package:querencia/features/animal_art/domain/usecases/load_animal_art.dart';

/// Registers the loading of the art of the animals (spec 008): the sources,
/// the repository and the use case, as lazy singletons.
///
/// The art lives in `assets/sprites/`, which only the dev flavor has, so only
/// `registerDebugTools` calls this: the prod app does not contain any of it.
void registerAnimalArt(GetIt container) {
  container
    ..registerLazySingleton<AnimalCatalogSource>(AnimalCatalogSource.new)
    ..registerLazySingleton<AnimalArtSource>(AnimalArtSource.new)
    ..registerLazySingleton<AnimalArtRepository>(
      () => AnimalArtRepositoryImpl(
        catalogSource: container<AnimalCatalogSource>(),
        artSource: container<AnimalArtSource>(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<LoadAnimalArt>(
      () => LoadAnimalArt(repository: container<AnimalArtRepository>()),
    );
}
