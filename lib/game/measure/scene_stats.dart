import 'package:equatable/equatable.dart';

/// What the game says about itself while it runs, for the counter of the dev
/// flavor (spec 008, RF-24): the animals, the frames and the memory of the
/// atlases.
class SceneStats extends Equatable {
  /// Creates the data.
  const SceneStats({
    required this.visible,
    required this.total,
    required this.fps,
    required this.frameMillis,
    required this.textureBytes,
  });

  /// Nothing measured yet.
  static const SceneStats empty = SceneStats(
    visible: 0,
    total: 0,
    fps: 0,
    frameMillis: 0,
    textureBytes: 0,
  );

  /// Animals that are drawn (inside the view and its margin).
  final int visible;

  /// Animals in the scene, drawn or not.
  final int total;

  /// Frames per second over the last half second.
  final double fps;

  /// Milliseconds between two frames, on average, over the same time.
  final double frameMillis;

  /// Bytes the loaded atlases take as textures (width x height x 4).
  final int textureBytes;

  @override
  List<Object?> get props => [visible, total, fps, frameMillis, textureBytes];
}
