import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/core/ui/safe_zone.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/presentation/bloc/map_test_bloc.dart';
import 'package:querencia/features/map/presentation/widgets/map_error_view.dart';
import 'package:querencia/features/world_time/presentation/widgets/world_time_debug_link.dart';
import 'package:querencia/game/map/map_game.dart';
import 'package:querencia/game/world_time/world_time_inputs.dart';

/// Builds what is shown for a valid [map]: the game, unless a test says
/// otherwise.
typedef MapGameBuilder = Widget Function(BuildContext context, WorldMap map);

/// The screen of the test map: the loading, the game with the map, or the
/// error. It only shows the state of [MapTestBloc], which must be above it,
/// and holds no game rules.
class MapTestPage extends StatelessWidget {
  /// Creates the screen.
  ///
  /// `gameBuilder` replaces the Flame game, which tests do while they do not
  /// want its endless loop. [showTechnicalDetails] lists the issues of an
  /// invalid map (the dev flavor).
  const MapTestPage({
    this.showTechnicalDetails = false,
    this.gameBuilder,
    super.key,
  });

  /// Whether the error screen lists the technical details.
  final bool showTechnicalDetails;

  /// Builds what is shown instead of the Flame game, if given.
  final MapGameBuilder? gameBuilder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MapTestBloc, MapTestState>(
      builder: (context, state) => switch (state) {
        MapTestLoading() => const _LoadingView(),
        MapTestReady(:final map, :final worldTime) => _ReadyView(
          child:
              gameBuilder?.call(context, map) ??
              _GameView(map: map, worldTime: worldTime),
        ),
        MapTestFailed(:final failure) => MapErrorView(
          failure: failure,
          showTechnicalDetails: showTechnicalDetails,
        ),
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return Scaffold(
      body: SafeZone(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.buttonGap),
                Text(
                  texts.mapTestLoading,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadyView extends StatelessWidget {
  const _ReadyView({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: child),
          const SafeZone(
            child: Align(
              alignment: Alignment.topLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BackButton(),
                  SizedBox(width: AppSpacing.buttonGap),
                  WorldTimeDebugButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameView extends StatefulWidget {
  const _GameView({required this.map, this.worldTime});

  final WorldMap map;

  // The light and the weather of the hour, if they could be loaded.
  final WorldTimeInputs? worldTime;

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView> {
  // Created once, so the game is not loaded again when the screen rebuilds.
  late final MapGame _game = MapGame(
    map: widget.map,
    worldTime: widget.worldTime,
  );

  @override
  Widget build(BuildContext context) => WorldTimeDebugLink(
    game: _game,
    child: GameWidget(game: _game),
  );
}
