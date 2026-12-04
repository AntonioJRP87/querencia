import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';

/// Gives access to the rules of the controls and of the camera.
///
/// A file that cannot be read, or that has something wrong in it, comes back
/// as a `DesignDataFailure` with the issues of that file.
abstract interface class ControlsRepository {
  /// Reads the rules of the controls (`controls_rules.json`).
  Future<Either<Failure, ControlsRules>> loadControlsRules();

  /// Reads the rules of the camera (`camera_rules.json`).
  Future<Either<Failure, CameraRules>> loadCameraRules();

  /// Reads the rules of the action button (`action_rules.json`).
  Future<Either<Failure, ActionRules>> loadActionRules();
}
