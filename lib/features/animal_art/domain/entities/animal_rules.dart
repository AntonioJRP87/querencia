import 'package:equatable/equatable.dart';

/// How the animals are drawn and animated (design data `animal_art.json`).
class AnimalRules extends Equatable {
  /// Creates the rules.
  const AnimalRules({
    required this.fps,
    required this.idleBelowTilesPerSecond,
    required this.playbackMin,
    required this.playbackMax,
    required this.directionHysteresisDegrees,
    required this.shadowWidthRatio,
    required this.shadowHeightRatio,
    required this.shadowOpacity,
    required this.cullMarginTiles,
    required this.strideTolerance,
  });

  /// Frames per second of every animation.
  final int fps;

  /// Below this ground speed (tiles/s) an animal rests.
  final double idleBelowTilesPerSecond;

  /// Slowest playback speed, as a fraction of the normal one.
  final double playbackMin;

  /// Fastest playback speed, as a fraction of the normal one.
  final double playbackMax;

  /// Degrees past the limit of its sector that the heading must go for the
  /// animal to change direction.
  final double directionHysteresisDegrees;

  /// Width of the shadow, as a fraction of the width of the body.
  final double shadowWidthRatio;

  /// Height of the shadow, as a fraction of the width of the body.
  final double shadowHeightRatio;

  /// Opacity of the shadow, from 0 to 1.
  final double shadowOpacity;

  /// Margin, in tiles, around the view where animals are still drawn.
  final double cullMarginTiles;

  /// How far (as a fraction) the stride of an animation may be from its
  /// nominal speed.
  final double strideTolerance;

  @override
  List<Object?> get props => [
    fps,
    idleBelowTilesPerSecond,
    playbackMin,
    playbackMax,
    directionHysteresisDegrees,
    shadowWidthRatio,
    shadowHeightRatio,
    shadowOpacity,
    cullMarginTiles,
    strideTolerance,
  ];
}
