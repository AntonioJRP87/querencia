import 'package:freezed_annotation/freezed_annotation.dart';

part 'camera_rules.freezed.dart';

/// The rules of the camera, read from `assets/data/camera_rules.json`.
@freezed
abstract class CameraRules with _$CameraRules {
  /// Creates the rules from their values.
  const factory CameraRules({
    /// Zoom of the camera, which does not change while playing.
    required double zoom,

    /// Time the camera takes to cover 98 % of the way to what it follows.
    required double settleSeconds,

    /// Part, from above 0 up to 1, of the width and of the height of the
    /// screen that the central zone takes.
    required double centralZoneFraction,

    /// Distance, in logical pixels, under which the camera is set exactly on
    /// what it follows.
    required double snapDp,

    /// Weight of the dog in the point that the camera follows, from 0 to 1;
    /// the player has the rest.
    required double followerWeight,
  }) = _CameraRules;
}
