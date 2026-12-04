import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';

part 'controls_setup.freezed.dart';

/// Everything that the game of the controls needs to start, already checked:
/// the map and the rules of the controls, of the camera and of the action
/// button.
@freezed
abstract class ControlsSetup with _$ControlsSetup {
  /// Creates the setup from its three parts.
  const factory ControlsSetup({
    required WorldMap map,
    required ControlsRules controls,
    required CameraRules camera,
    required ActionRules action,
  }) = _ControlsSetup;
}
