import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/time/game_clock.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_failure.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_set.dart';
import 'package:querencia/features/animal_art/domain/usecases/load_animal_art.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/services/joystick_model.dart';
import 'package:querencia/features/controls/domain/usecases/load_controls_setup.dart';
import 'package:querencia/features/controls/domain/usecases/validate_action_texts.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_event.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_state.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';
import 'package:querencia/features/world_scene/domain/usecases/load_world_scene.dart';
import 'package:querencia/features/world_time/presentation/world_time_inputs_loader.dart';
import 'package:querencia/game/art/art_bundle.dart';
import 'package:querencia/game/art/atlas_loader.dart';

export 'package:querencia/features/controls/presentation/bloc/controls_test_event.dart';
export 'package:querencia/features/controls/presentation/bloc/controls_test_state.dart';

/// Loads the big test map, the rules and (in the dev flavor) the art for the
/// game of the controls, tells the screen how it went and keeps the side of
/// the joystick and the number of hens.
///
/// If something is not valid, every issue is written to the log (not only the
/// first one), so the whole list can be fixed at once. A load that takes more
/// than [slowLoadAfter] says so in its state, and how long it took goes to the
/// log (spec 008, RF-22). The art is freed when the bloc is closed, which is
/// when the player leaves the map (RF-23). The side of the joystick is only
/// kept in memory while the screen is open: it is a tool of the dev flavor
/// until the settings exist.
class ControlsTestBloc extends Bloc<ControlsTestEvent, ControlsTestState> {
  /// Creates the bloc.
  ///
  /// With the use cases of the art and of the scene it also loads the art of
  /// the dog and the hen and the scene of the big map; without them the game
  /// keeps the test dog. `loadBundle` decodes the atlases of the art that was
  /// read. With `loadWorldTime` the game also shows the light and the
  /// weather of the hour (spec 009, RF-12).
  ControlsTestBloc({
    required this._loadSetup,
    required this._validateTexts,
    required this._logger,
    this._loadArt,
    this._loadScene,
    this._clock,
    this._loadWorldTime,
    this.slowLoadAfter = defaultSlowLoad,
    Future<ArtBundle> Function(AnimalArtSet set)? loadBundle,
  }) : _loadBundle = loadBundle ?? ArtBundle.load,
       super(const ControlsTestState.loading()) {
    on<ControlsTestOpened>(_onOpened);
    on<JoystickSideChanged>(_onSideChanged);
    on<HenCountChanged>(_onHenCountChanged);
  }

  /// How long a load may take before it is called slow: the 2 seconds that
  /// the GDD gives to a load.
  static const Duration defaultSlowLoad = Duration(seconds: 2);

  /// The ids of the animals whose art is loaded.
  static const List<String> animalIds = ['dog', 'hen', 'player'];

  /// The scene of the big map in `world_scenes.json`.
  static const String sceneId = 'mapa_grande';

  /// How long the load may take before the state says that it is slow.
  final Duration slowLoadAfter;

  final LoadControlsSetup _loadSetup;
  final ValidateActionTexts _validateTexts;
  final AppLogger _logger;
  final LoadAnimalArt? _loadArt;
  final LoadWorldScene? _loadScene;
  final GameClock? _clock;
  final WorldTimeInputsLoader? _loadWorldTime;
  final Future<ArtBundle> Function(AnimalArtSet set) _loadBundle;

  JoystickSide _side = JoystickModel.defaultSide;
  ArtBundle? _art;
  Timer? _slowTimer;

  Future<void> _onOpened(
    ControlsTestOpened event,
    Emitter<ControlsTestState> emit,
  ) async {
    // A bloc always emits its first state, even if it is the initial one.
    if (state != const ControlsTestState.loading()) {
      emit(const ControlsTestState.loading());
    }
    // What was loaded the last time is not needed any more.
    _art?.dispose();
    _art = null;

    var loading = true;
    _slowTimer?.cancel();
    _slowTimer = Timer(slowLoadAfter, () {
      if (loading && !emit.isDone) {
        emit(const ControlsTestState.loading(slow: true));
      }
    });
    try {
      await _open(event, emit);
    } finally {
      loading = false;
      _slowTimer?.cancel();
      _slowTimer = null;
    }
  }

  Future<void> _open(
    ControlsTestOpened event,
    Emitter<ControlsTestState> emit,
  ) async {
    final started = _clock?.now();
    final result = await _loadSetup(
      LoadControlsSetupParams(fileName: event.fileName),
    );
    // The texts of the button are checked once the rules are known: a text
    // that does not fit is a configuration error, like a bad rule.
    final checked = await result.match<Future<Either<Failure, ControlsSetup>>>(
      (failure) async => left(failure),
      (setup) async => (await _validateTexts(setup.action)).map((_) => setup),
    );
    final setup = checked.toNullable();
    if (setup == null) {
      _fail(checked.getLeft().toNullable()!, emit);
      return;
    }

    final loadArt = _loadArt;
    final loadScene = _loadScene;
    if (loadArt == null || loadScene == null) {
      final worldTime = await _loadWorldTime?.call();
      emit(ControlsTestState.ready(setup, _side, worldTime: worldTime));
      return;
    }

    final art = await loadArt(const LoadAnimalArtParams(animalIds: animalIds));
    final artSet = art.toNullable();
    if (artSet == null) {
      _fail(art.getLeft().toNullable()!, emit);
      return;
    }
    final scene = await loadScene(const LoadWorldSceneParams(sceneId: sceneId));
    final sceneSetup = scene.toNullable();
    if (sceneSetup == null) {
      _fail(scene.getLeft().toNullable()!, emit);
      return;
    }

    final ArtBundle bundle;
    try {
      bundle = await _loadBundle(artSet);
    } on AtlasLoadException catch (error) {
      _fail(_undecodable(artSet, error), emit);
      return;
    }
    _art = bundle;
    final worldTime = await _loadWorldTime?.call();

    if (started != null) {
      final took = _clock!.now().difference(started);
      _logger.info(
        'Art loaded in ${(took.inMilliseconds / 1000).toStringAsFixed(1)} s',
      );
    }
    emit(
      ControlsTestState.ready(
        setup,
        _side,
        art: bundle,
        scene: sceneSetup,
        hens: sceneSetup.scene.henCount,
        worldTime: worldTime,
      ),
    );
  }

  // The model that has the atlas that failed, so the message names it.
  AnimalArtFailure _undecodable(AnimalArtSet set, AtlasLoadException error) {
    var model = error.atlas;
    for (final asset in set.assets.values) {
      if (asset.atlasBytes.containsKey(error.atlas)) model = asset.art.model;
    }
    return AnimalArtFailure(
      AnimalArtProblem.undecodable,
      model,
      'the PNG of the atlas ${error.atlas} cannot be decoded',
    );
  }

  void _fail(Failure failure, Emitter<ControlsTestState> emit) {
    if (failure is DesignDataFailure) {
      for (final issue in failure.issues) {
        _logger.error('Controls test issue: $issue');
      }
    } else {
      _logger.error(failure.message, error: failure.cause);
    }
    emit(ControlsTestState.failed(failure));
  }

  void _onSideChanged(
    JoystickSideChanged event,
    Emitter<ControlsTestState> emit,
  ) {
    _side = event.side;
    final current = state;
    // Nothing to give a new side to until the game is ready; it will have it.
    if (current is ControlsTestReady) {
      emit(current.copyWith(side: _side));
    }
  }

  void _onHenCountChanged(
    HenCountChanged event,
    Emitter<ControlsTestState> emit,
  ) {
    final current = state;
    if (current is! ControlsTestReady) return;
    emit(current.copyWith(hens: event.count.clamp(0, SceneSpec.maxHens)));
  }

  @override
  Future<void> close() {
    _slowTimer?.cancel();
    _slowTimer = null;
    _art?.dispose();
    _art = null;
    return super.close();
  }
}
