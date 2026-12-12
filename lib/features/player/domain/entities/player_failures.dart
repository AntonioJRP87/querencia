import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';

/// The catalog of the player, or the index of its art, is not valid (RF-3).
/// It is an error of configuration: every issue names the file, the field
/// and what is wrong.
class PlayerCatalogFailure extends Failure {
  /// Creates the failure with every [issues] found.
  const PlayerCatalogFailure(this.issues)
    : super('The catalog of the player is not valid');

  /// Everything that is wrong.
  final List<DesignDataIssue> issues;

  @override
  String get message =>
      '${super.message}: ${issues.length} issue(s)\n${issues.join('\n')}';

  @override
  List<Object?> get props => [issues];
}

/// The catalog of the player has nothing in it (RF-3): an error of
/// configuration, never an invisible player.
class EmptyPlayerCatalogFailure extends Failure {
  /// Creates the failure for the catalog [file].
  const EmptyPlayerCatalogFailure(this.file)
    : super('The catalog of the player is empty');

  /// The file of the catalog.
  final String file;

  @override
  String get message => '${super.message}: $file';

  @override
  List<Object?> get props => [file];
}

/// The art of a layer of the player is missing, cannot be read or cannot be
/// decoded (RF-22, RF-23). It names the [layer].
class PlayerArtFailure extends Failure {
  /// Creates the failure of [layer], with what is wrong in [detail].
  const PlayerArtFailure(this.layer, this.detail, {super.cause})
    : super('Art of a layer of the player');

  /// The layer whose art failed.
  final PlayerLayer layer;

  /// What is wrong, in words.
  final String detail;

  @override
  String get message => 'Art of ${layer.modelId}: $detail';

  @override
  List<Object?> get props => [layer, detail, cause];
}

/// There is no player to ask: no map with the player is open.
class NoPlayerFailure extends Failure {
  /// Creates the failure.
  const NoPlayerFailure() : super('No map with the player is open');
}

/// A tool that the animation does not use was asked for (RF-18).
class InvalidToolFailure extends Failure {
  /// Creates the failure of [tool] in [animation].
  const InvalidToolFailure(this.animation, this.tool)
    : super('A tool that the animation does not use');

  /// The animation that was asked for.
  final PlayerAnimation animation;

  /// The tool that it does not use.
  final String tool;

  @override
  String get message => '${animation.wire} is not done with $tool';

  @override
  List<Object?> get props => [animation, tool];
}

/// A clip of the player does not fit in one baked atlas.
class ClipTooBigFailure extends Failure {
  /// Creates the failure of a clip that needs [width] × [height] pixels.
  const ClipTooBigFailure(this.width, this.height, this.maxSize)
    : super('A clip does not fit in one atlas');

  /// Width it needs.
  final int width;

  /// Height it needs.
  final int height;

  /// The biggest side of an atlas.
  final int maxSize;

  @override
  String get message =>
      '${super.message}: it needs $width × $height and the most is $maxSize';

  @override
  List<Object?> get props => [width, height, maxSize];
}
