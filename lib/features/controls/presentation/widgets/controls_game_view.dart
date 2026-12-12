import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_bloc.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_state.dart';
import 'package:querencia/features/controls/presentation/l10n_action_text_catalog.dart';
import 'package:querencia/features/controls/presentation/widgets/animal_counter.dart';
import 'package:querencia/features/controls/presentation/widgets/measurement_panel.dart';
import 'package:querencia/features/controls/presentation/widgets/touch_surface.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';
import 'package:querencia/features/world_scene/domain/usecases/load_world_scene.dart';
import 'package:querencia/features/world_time/presentation/widgets/world_time_debug_link.dart';
import 'package:querencia/game/art/art_bundle.dart';
import 'package:querencia/game/controls/controls_game.dart';
import 'package:querencia/game/measure/frame_probe.dart';
import 'package:querencia/game/world_time/world_time_inputs.dart';

/// Makes the game of the controls for [setup], with the joystick on [side].
/// Tests give their own, with the bundle of the maps that they have.
typedef ControlsGameFactory =
    ControlsGame Function(ControlsSetup setup, JoystickSide side);

/// The Flame game of the controls under the surface that gives it the fingers.
///
/// The game is made once and is not made again when the screen is rebuilt; a
/// change of [side] is given to the game that is already running.
class ControlsGameView extends StatefulWidget {
  /// Creates the view of the game for [setup].
  ///
  /// Whatever the game finds that is not as it should be is written with
  /// [logger]. [createGame] replaces the way the game is made, for tests.
  const ControlsGameView({
    required this.setup,
    required this.side,
    this.logger,
    this.createGame,
    this.art,
    this.scene,
    this.hens = 0,
    this.onHensChanged,
    this.worldTime,
    super.key,
  });

  /// The map and the rules of the game.
  final ControlsSetup setup;

  /// The side of the screen where the joystick is.
  final JoystickSide side;

  /// Where the game writes what it finds, if anywhere.
  final AppLogger? logger;

  /// Replaces the way that the game is made, if given.
  final ControlsGameFactory? createGame;

  /// The art of the animals, if the game draws them (dev flavor): with it the
  /// game has the real dog and, with a [scene], the hens, and the view shows
  /// the counter. The screen owns it and frees it.
  final ArtBundle? art;

  /// The scene of the map: the rules of the hens and their seed.
  final WorldSceneSetup? scene;

  /// How many hens there should be. A change is given to the running game.
  final int hens;

  /// Called with the number of hens that the counter asked for.
  final ValueChanged<int>? onHensChanged;

  /// The light and the weather of the hour, if the game shows them (spec
  /// 009, RF-12).
  final WorldTimeInputs? worldTime;

  @override
  State<ControlsGameView> createState() => _ControlsGameViewState();
}

class _ControlsGameViewState extends State<ControlsGameView> {
  // Made once, so the game is not loaded again when the screen rebuilds.
  late final ControlsGame _game =
      widget.createGame?.call(widget.setup, widget.side) ??
      ControlsGame(
        setup: widget.setup,
        joystickSide: widget.side,
        logger: widget.logger,
        art: widget.art,
        scene: widget.scene,
        devicePixelRatio: _pixelRatio,
        probe: _probe,
        worldTime: widget.worldTime,
      );

  // Only where the game draws the animals (dev flavor): it measures them.
  late final FrameProbe? _probe = widget.art == null
      ? null
      : (FrameProbe(clock: StopwatchMeasureClock())..attach());
  late final MeasurementBloc? _measurement = _probe == null
      ? null
      : MeasurementBloc(
          probe: _probe,
          logger: widget.logger ?? DeveloperLogger(),
        );

  // Read once, with the game.
  late final double _pixelRatio = MediaQuery.devicePixelRatioOf(context);

  @override
  void didUpdateWidget(ControlsGameView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.side != widget.side) _game.joystickSide = widget.side;
    if (oldWidget.hens != widget.hens) _changeHens();
  }

  Map<String, String>? _texts;

  @override
  void dispose() {
    unawaited(_measurement?.close());
    unawaited(_probe?.dispose());
    super.dispose();
  }

  // The scene of the measure goes to the game when it is chosen and when the
  // measure begins (the counter may have changed the hens in between).
  void _placeScene(MeasurementState state) {
    if (widget.art == null || widget.scene == null) return;
    unawaited(_game.setMeasurementScene(state.animals));
  }

  // The game keeps a number that comes before it has loaded and uses it.
  void _changeHens() {
    if (widget.art == null || widget.scene == null) return;
    unawaited(_game.setHenCount(widget.hens));
  }

  @override
  Widget build(BuildContext context) {
    // The texts of the button come translated; a change of language rebuilds
    // this (the localizations are an inherited widget) and the button shows
    // the new ones at once.
    final texts = L10nActionTextCatalog.textsOf(AppLocalizations.of(context));
    if (!mapEquals(texts, _texts)) {
      _texts = texts;
      _game.actionTexts = texts;
    }
    final surface = TouchSurface(
      game: _game,
      child: WorldTimeDebugLink(
        game: _game,
        child: GameWidget(game: _game),
      ),
    );
    final onHensChanged = widget.onHensChanged;
    final measurement = _measurement;
    if (widget.art == null || onHensChanged == null || measurement == null) {
      return surface;
    }
    return BlocProvider<MeasurementBloc>.value(
      value: measurement,
      child: MultiBlocListener(
        listeners: [
          BlocListener<MeasurementBloc, MeasurementState>(
            listenWhen: (before, now) =>
                before.animals != now.animals ||
                (!before.busy && now is MeasurementWarming),
            listener: (_, state) => _placeScene(state),
          ),
          // The base and the worst case of the light (spec 009, RNF-1).
          BlocListener<MeasurementBloc, MeasurementState>(
            listenWhen: (before, now) => before.light != now.light,
            listener: (_, state) => _game.setMeasureLight(state.light),
          ),
        ],
        child: _stack(surface, measurement, onHensChanged),
      ),
    );
  }

  Widget _stack(
    Widget surface,
    MeasurementBloc measurement,
    ValueChanged<int> onHensChanged,
  ) {
    return Stack(
      children: [
        Positioned.fill(child: surface),
        SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: AnimalCounter(
              stats: _game.stats,
              hens: widget.hens,
              maxHens: SceneSpec.maxHens,
              // The measure keeps the scene it began with.
              onHensChanged: (count) {
                if (!measurement.state.busy) onHensChanged(count);
              },
            ),
          ),
        ),
        const SafeArea(
          child: Align(
            // Free of the back arrow, the counter, the switch of side and the
            // thumbs: the bottom centre.
            alignment: Alignment.bottomCenter,
            child: MeasurementPanel(),
          ),
        ),
      ],
    );
  }
}
