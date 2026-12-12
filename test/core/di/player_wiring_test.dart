import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:querencia/core/config/app_config.dart';
import 'package:querencia/core/config/flavor.dart';
import 'package:querencia/core/database/database_opener.dart';
import 'package:querencia/core/di/injection_container.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/player/data/datasources/player_art_source.dart';
import 'package:querencia/features/player/data/datasources/player_catalog_source.dart';
import 'package:querencia/features/player/domain/player_channel.dart';
import 'package:querencia/features/player/domain/repositories/player_repository.dart';
import 'package:querencia/features/player/domain/usecases/change_player_look.dart';
import 'package:querencia/features/player/domain/usecases/load_player_catalog.dart';
import 'package:querencia/features/player/domain/usecases/load_player_clip_art.dart';
import 'package:querencia/features/player/domain/usecases/load_player_look_art.dart';
import 'package:querencia/features/player/domain/usecases/play_player_animation.dart';
import 'package:querencia/features/player/domain/usecases/set_player_tired.dart';

/// The player (spec 010) in the container of the real app, in both flavors:
/// the art and the catalog of the player go in prod too (RF-28).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('querencia_pl_'));

  tearDown(() async {
    getIt.allowReassignment = false;
    await resetDependencies();
    if (folder.existsSync()) folder.deleteSync(recursive: true);
  });

  Future<void> configure(Flavor flavor) => configureDependencies(
    AppConfig(flavor),
    extra: [
      (GetIt container) {
        container
          ..allowReassignment = true
          ..registerLazySingleton<DatabaseOpener>(
            () => DatabaseOpener(
              directory: () async => folder,
              logger: container<AppLogger>(),
            ),
          );
      },
    ],
  );

  for (final flavor in Flavor.values) {
    test('$flavor resolves every registration of the player, one for '
        'all', () async {
      await configure(flavor);

      final singletons = <Object Function()>[
        getIt.get<PlayerCatalogSource>,
        getIt.get<PlayerArtSource>,
        getIt.get<PlayerRepository>,
        getIt.get<PlayerChannel>,
        getIt.get<LoadPlayerCatalog>,
        getIt.get<LoadPlayerLookArt>,
        getIt.get<LoadPlayerClipArt>,
        getIt.get<PlayPlayerAnimation>,
        getIt.get<ChangePlayerLook>,
        getIt.get<SetPlayerTired>,
      ];
      for (final resolve in singletons) {
        expect(resolve(), same(resolve()));
      }
    });
  }
}
