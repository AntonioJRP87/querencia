import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/world_scene/domain/usecases/load_world_scene.dart';
import 'package:querencia/game/art/art_bundle.dart';
import 'package:querencia/game/world_time/world_time_inputs.dart';

part 'controls_test_state.freezed.dart';

/// What the screen of the controls test shows.
@freezed
sealed class ControlsTestState with _$ControlsTestState {
  /// The map, the rules and the art are being read and checked. [slow] is set
  /// once it has taken longer than the loading should (2 seconds).
  const factory ControlsTestState.loading({@Default(false) bool slow}) =
      ControlsTestLoading;

  /// Everything is valid: the game can start with [setup], with the joystick
  /// on [side]. With [art] and a [scene] (dev only) it draws the real dog and
  /// [hens] hens; without them it keeps the test ones. With [worldTime] it
  /// shows the light and the weather of the hour (spec 009, RF-12).
  const factory ControlsTestState.ready(
    ControlsSetup setup,
    JoystickSide side, {
    ArtBundle? art,
    WorldSceneSetup? scene,
    @Default(0) int hens,
    WorldTimeInputs? worldTime,
  }) = ControlsTestReady;

  /// The setup could not be loaded, and why.
  const factory ControlsTestState.failed(Failure failure) = ControlsTestFailed;
}
