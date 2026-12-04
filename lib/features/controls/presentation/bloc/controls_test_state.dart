import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';

part 'controls_test_state.freezed.dart';

/// What the screen of the controls test shows.
@freezed
sealed class ControlsTestState with _$ControlsTestState {
  /// The map and the rules are being read and checked.
  const factory ControlsTestState.loading() = ControlsTestLoading;

  /// Everything is valid: the game can start with [setup], with the joystick
  /// on [side].
  const factory ControlsTestState.ready(
    ControlsSetup setup,
    JoystickSide side,
  ) = ControlsTestReady;

  /// The setup could not be loaded, and why.
  const factory ControlsTestState.failed(Failure failure) = ControlsTestFailed;
}
