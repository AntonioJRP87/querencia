import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Unit;
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/config/flavor_extensions.dart';
import 'package:querencia/core/di/deferred_use_case.dart';
import 'package:querencia/core/di/register_animal_art.dart';
import 'package:querencia/core/di/register_controls_test.dart';
import 'package:querencia/core/di/register_map_test.dart';
import 'package:querencia/core/di/register_world_scene.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/router/route_names.dart';
import 'package:querencia/core/time/adjustable_game_clock.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/core/time/system_game_clock.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_bloc.dart';
import 'package:querencia/features/controls/presentation/pages/controls_test_route.dart';
import 'package:querencia/features/debug_tools/presentation/bloc/debug_menu_bloc.dart';
import 'package:querencia/features/debug_tools/presentation/pages/debug_menu_page.dart';
import 'package:querencia/features/debug_tools/presentation/widgets/debug_choice_button.dart';
import 'package:querencia/features/debug_tools/presentation/widgets/debug_time_controls.dart';
import 'package:querencia/features/map/presentation/bloc/map_test_bloc.dart';
import 'package:querencia/features/map/presentation/pages/map_test_route.dart';
import 'package:querencia/features/session/domain/entities/dev_time_state.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';
import 'package:querencia/features/session/domain/usecases/load_dev_time_state.dart';
import 'package:querencia/features/session/domain/usecases/restore_dev_time.dart';
import 'package:querencia/features/session/domain/usecases/save_dev_time_state.dart';
import 'package:querencia/features/session/domain/usecases/simulate_absence.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';
import 'package:querencia/features/world_time/domain/entities/world_time_rules.dart';
import 'package:querencia/features/world_time/domain/usecases/get_displayed_weather_days.dart';
import 'package:querencia/features/world_time/domain/usecases/get_hemisphere.dart';
import 'package:querencia/features/world_time/domain/usecases/save_hemisphere_preference.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_bloc.dart';

/// Registers the debugging tools of the dev flavor. Only `main_dev` imports
/// this file, so the prod app does not contain any of it.
///
/// - The game clock of the whole app becomes an [AdjustableGameClock] on top
///   of the system clock, and every change of it is saved.
/// - The use cases of the tools, which need the open database, are looked up
///   only when they are used.
/// - The [FlavorExtensions] add the `/debug` route, the [DebugMenuBloc] and
///   the [WorldTimeDebugBloc] above the router (one each for the menu, the
///   test screen and the maps, so they never disagree), the controls of the
///   test screen and a startup step that puts the accelerated time of the
///   last session back.
/// - The test map (`registerMapTest`) with its `/map-test` route and the
///   button that opens it on the test screen.
/// - The big map with the controls (`registerControlsTest`), with its
///   `/controls-test` route and its button.
/// - The loading of the art of the animals (`registerAnimalArt`): the art
///   is only in the dev flavor.
/// - The loading of the scenes with their hens (`registerWorldScene`).
void registerDebugTools(GetIt container) {
  final base = SystemGameClock();

  Future<void> saveState(int speed, Duration offset) async {
    final saved = await DeferredUseCase<Unit, DevTimeState>(
      () => container<SaveDevTimeState>(),
    )(DevTimeState(speed: speed, offset: offset));
    saved.match(
      (failure) => container<AppLogger>().error(
        'The accelerated time cannot be saved',
        error: failure.cause ?? failure,
      ),
      (_) {},
    );
  }

  final clock = AdjustableGameClock(
    base: base,
    onChanged: (speed, offset) {
      unawaited(saveState(speed, offset));
    },
  );

  registerMapTest(container);
  registerControlsTest(container);
  registerAnimalArt(container);
  registerWorldScene(container);

  // Nothing has asked for the clock yet: replace the one of the core.
  if (container.isRegistered<GameClock>()) {
    // The container unregisters at once a registration without dispose.
    // ignore: discarded_futures
    container.unregister<GameClock>();
  }
  container
    ..registerSingleton<AdjustableGameClock>(clock)
    ..registerSingleton<GameClock>(clock)
    ..registerLazySingleton<SimulateAbsence>(
      () => SimulateAbsence(
        repository: container<SessionRepository>(),
        clock: container<GameClock>(),
      ),
    )
    ..registerLazySingleton<LoadDevTimeState>(
      () => LoadDevTimeState(container<SessionRepository>()),
    )
    ..registerLazySingleton<SaveDevTimeState>(
      () => SaveDevTimeState(container<SessionRepository>()),
    )
    ..registerLazySingleton<RestoreDevTime>(
      () => RestoreDevTime(
        repository: container<SessionRepository>(),
        clock: clock,
        base: base,
      ),
    )
    ..registerSingleton<FlavorExtensions>(
      FlavorExtensions(
        routes: [
          GoRoute(
            path: RoutePaths.debug,
            name: RouteNames.debug,
            builder: (context, state) => const DebugMenuPage(),
          ),
          GoRoute(
            path: RoutePaths.mapTest,
            name: RouteNames.mapTest,
            builder: (context, state) =>
                MapTestRoute(create: () => container<MapTestBloc>()),
          ),
          GoRoute(
            path: RoutePaths.controlsTest,
            name: RouteNames.controlsTest,
            builder: (context, state) => ControlsTestRoute(
              create: () => container<ControlsTestBloc>(),
              logger: container<AppLogger>(),
            ),
          ),
        ],
        aboveRouter: (child) => MultiBlocProvider(
          providers: [
            BlocProvider<DebugMenuBloc>(
              create: (context) => DebugMenuBloc(
                clock: clock,
                simulateAbsence: DeferredUseCase(
                  () => container<SimulateAbsence>(),
                ),
                autosaveBloc: context.read<AutosaveBloc>(),
                localeBloc: context.read<LocaleBloc>(),
                logger: container<AppLogger>(),
              ),
            ),
            // One for the menu and for the maps, so what is forced in the
            // menu is what the maps show (spec 009, RF-47). Its section reads
            // it when it opens, once the database is open.
            BlocProvider<WorldTimeDebugBloc>(
              create: (context) => WorldTimeDebugBloc(
                getHemisphere: container<GetHemisphere>(),
                saveHemispherePreference: container<SaveHemispherePreference>(),
                getDisplayedWeatherDays: container<GetDisplayedWeatherDays>(),
                rules: container<WorldTimeRules>(),
                clock: clock,
                logger: container<AppLogger>(),
              ),
            ),
          ],
          child: child,
        ),
        homeTestControls: _homeTestControls,
        afterDatabaseOpen: [
          () async {
            final restored = await container<RestoreDevTime>()(
              const NoParams(),
            );
            restored.match(
              (failure) => container<AppLogger>().error(
                'The accelerated time cannot be restored',
                error: failure.cause ?? failure,
              ),
              (_) {},
            );
          },
        ],
      ),
    );
}

Widget _homeTestControls(BuildContext context) {
  final texts = AppLocalizations.of(context);

  return Padding(
    padding: const EdgeInsets.only(top: AppSpacing.buttonGap),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const DebugTimeControls(),
        const SizedBox(height: AppSpacing.buttonGap),
        DebugChoiceButton(
          label: texts.homeTestOpenDebug,
          onPressed: () => unawaited(context.push(RoutePaths.debug)),
        ),
        const SizedBox(height: AppSpacing.buttonGap),
        DebugChoiceButton(
          label: texts.mapTestOpen,
          onPressed: () => unawaited(context.push(RoutePaths.mapTest)),
        ),
        const SizedBox(height: AppSpacing.buttonGap),
        DebugChoiceButton(
          label: texts.bigMapOpen,
          onPressed: () => unawaited(context.push(RoutePaths.controlsTest)),
        ),
      ],
    ),
  );
}
