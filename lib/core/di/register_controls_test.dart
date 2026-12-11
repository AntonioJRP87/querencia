import 'package:get_it/get_it.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/time/system_game_clock.dart';
import 'package:querencia/features/animal_art/domain/usecases/load_animal_art.dart';
import 'package:querencia/features/camera/data/datasources/camera_rules_source.dart';
import 'package:querencia/features/controls/data/datasources/action_rules_source.dart';
import 'package:querencia/features/controls/data/datasources/controls_rules_source.dart';
import 'package:querencia/features/controls/data/repositories/controls_repository_impl.dart';
import 'package:querencia/features/controls/domain/repositories/controls_repository.dart';
import 'package:querencia/features/controls/domain/services/action_text_catalog.dart';
import 'package:querencia/features/controls/domain/usecases/load_controls_setup.dart';
import 'package:querencia/features/controls/domain/usecases/validate_action_texts.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_bloc.dart';
import 'package:querencia/features/controls/presentation/l10n_action_text_catalog.dart';
import 'package:querencia/features/map/domain/usecases/load_map.dart';
import 'package:querencia/features/world_scene/domain/usecases/load_world_scene.dart';
import 'package:querencia/features/world_time/presentation/world_time_inputs_loader.dart';

/// Registers the big map with the controls: the sources, the repository and
/// the use case, as lazy singletons, and the bloc of its screen, which is a
/// new one each time.
///
/// It uses the `LoadMap` of `registerMapTest`, and the use cases of
/// `registerAnimalArt` and `registerWorldScene`, which have to be registered
/// first. `FindPath` is not here: it needs the rules, which are only known
/// once they are loaded, so each game makes its own with them. Only
/// `registerDebugTools` calls this, so the prod app does not contain any of it.
void registerControlsTest(GetIt container) {
  container
    ..registerLazySingleton<ControlsRulesSource>(ControlsRulesSource.new)
    ..registerLazySingleton<CameraRulesSource>(CameraRulesSource.new)
    ..registerLazySingleton<ActionRulesSource>(ActionRulesSource.new)
    ..registerLazySingleton<ControlsRepository>(
      () => ControlsRepositoryImpl(
        controlsSource: container<ControlsRulesSource>(),
        cameraSource: container<CameraRulesSource>(),
        actionSource: container<ActionRulesSource>(),
        logger: container<AppLogger>(),
      ),
    )
    ..registerLazySingleton<LoadControlsSetup>(
      () => LoadControlsSetup(
        loadMap: container<LoadMap>(),
        repository: container<ControlsRepository>(),
      ),
    )
    ..registerLazySingleton<ActionTextCatalog>(L10nActionTextCatalog.new)
    ..registerLazySingleton<ValidateActionTexts>(
      () => ValidateActionTexts(container<ActionTextCatalog>()),
    )
    ..registerFactory<ControlsTestBloc>(
      () => ControlsTestBloc(
        loadSetup: container<LoadControlsSetup>(),
        validateTexts: container<ValidateActionTexts>(),
        logger: container<AppLogger>(),
        loadArt: container<LoadAnimalArt>(),
        loadScene: container<LoadWorldScene>(),
        // The real time, not the adjustable one of the dev tools: how long the
        // art takes to load does not depend on the speed of the game.
        clock: SystemGameClock(),
        loadWorldTime: container<WorldTimeInputsLoader>(),
      ),
    );
}
