import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';

part 'controls_test_event.freezed.dart';

/// What can happen on the screen of the controls test.
@freezed
sealed class ControlsTestEvent with _$ControlsTestEvent {
  /// The screen opened: load the map in the file [fileName] and the rules.
  const factory ControlsTestEvent.opened(String fileName) = ControlsTestOpened;

  /// The player chose the side of the screen for the joystick.
  const factory ControlsTestEvent.sideChanged(JoystickSide side) =
      JoystickSideChanged;

  /// The number of hens on the map was changed (dev only; the bloc keeps it
  /// from 0 to the most the scene allows).
  const factory ControlsTestEvent.henCountChanged(int count) = HenCountChanged;
}
