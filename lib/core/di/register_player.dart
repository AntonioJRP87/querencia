import 'package:get_it/get_it.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/player/data/datasources/player_art_source.dart';
import 'package:querencia/features/player/data/datasources/player_catalog_source.dart';
import 'package:querencia/features/player/data/repositories/player_repository_impl.dart';
import 'package:querencia/features/player/domain/player_channel.dart';
import 'package:querencia/features/player/domain/repositories/player_repository.dart';
import 'package:querencia/features/player/domain/usecases/change_player_look.dart';
import 'package:querencia/features/player/domain/usecases/load_player_catalog.dart';
import 'package:querencia/features/player/domain/usecases/load_player_clip_art.dart';
import 'package:querencia/features/player/domain/usecases/load_player_look_art.dart';
import 'package:querencia/features/player/domain/usecases/play_player_animation.dart';
import 'package:querencia/features/player/domain/usecases/set_player_tired.dart';

/// Registers the player (spec 010) in both flavors: its catalog and its art
/// go in prod too (RF-28). It goes before the screens that open a map with
/// the player, such as the controls test of the dev flavor.
///
/// The [PlayerChannel] is one for the whole app: the player of the open map
/// attaches to it and the use cases reach the player through it. Nothing is
/// read until a use case is called.
void registerPlayer(GetIt container) {
  container
    ..registerLazySingleton<PlayerCatalogSource>(PlayerCatalogSource.new)
    ..registerLazySingleton<PlayerArtSource>(PlayerArtSource.new)
    ..registerLazySingleton<PlayerRepository>(
      () => PlayerRepositoryImpl(
        catalogSource: container<PlayerCatalogSource>(),
        artSource: container<PlayerArtSource>(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<PlayerChannel>(PlayerChannel.new)
    ..registerLazySingleton<LoadPlayerCatalog>(
      () => LoadPlayerCatalog(repository: container<PlayerRepository>()),
    )
    ..registerLazySingleton<LoadPlayerLookArt>(
      () => LoadPlayerLookArt(repository: container<PlayerRepository>()),
    )
    ..registerLazySingleton<LoadPlayerClipArt>(
      () => LoadPlayerClipArt(repository: container<PlayerRepository>()),
    )
    ..registerLazySingleton<PlayPlayerAnimation>(
      () => PlayPlayerAnimation(channel: container<PlayerChannel>()),
    )
    ..registerLazySingleton<ChangePlayerLook>(
      () => ChangePlayerLook(channel: container<PlayerChannel>()),
    )
    ..registerLazySingleton<SetPlayerTired>(
      () => SetPlayerTired(channel: container<PlayerChannel>()),
    );
}
