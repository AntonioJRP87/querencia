import 'package:equatable/equatable.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';

/// The animation that an animal plays and how fast.
class AnimationChoice extends Equatable {
  /// Creates the choice.
  const AnimationChoice({required this.name, required this.playback});

  /// Name of the animation (`idle`, `walk` or `run`).
  final String name;

  /// Speed of the playback as a fraction of the normal one.
  final double playback;

  @override
  List<Object?> get props => [name, playback];
}

/// Chooses the animation of an animal from how fast it really moves.
///
/// It rests below the idle speed of the rules; it walks from there up to the
/// middle of its nominal walking and running speeds; it runs above that. An
/// animal that cannot run walks whenever it moves. The animation plays at the
/// real speed over the nominal one of that animation, held between the least
/// and the most of the rules, so that feet do not skate (spec 008, RF-10,
/// RF-11).
class AnimationSelector {
  /// Creates a selector with the rules of the animals.
  const AnimationSelector(this._rules);

  final AnimalRules _rules;

  /// The animation of [art] for an animal that moves at [tilesPerSecond] on
  /// the ground, with the nominal speeds that [controls] give.
  ///
  /// Throws a [StateError] if [art] has no `idle` or no `walk`: the data are
  /// checked when they are read, so it is a programming error.
  AnimationChoice pick({
    required AnimalArt art,
    required ControlsRules controls,
    required double tilesPerSecond,
  }) {
    final idle = art.animations['idle'];
    final walk = art.animations['walk'];
    if (idle == null || walk == null) {
      throw StateError('The animal ${art.id} has no idle or no walk.');
    }
    if (!tilesPerSecond.isFinite ||
        tilesPerSecond < _rules.idleBelowTilesPerSecond) {
      return const AnimationChoice(name: 'idle', playback: 1);
    }

    final walkSpeed = walk.resolve(controls);
    final run = art.animations['run'];
    if (run != null) {
      final runSpeed = run.resolve(controls);
      if (tilesPerSecond > (walkSpeed + runSpeed) / 2) {
        return AnimationChoice(
          name: 'run',
          playback: _playback(tilesPerSecond, runSpeed),
        );
      }
    }
    return AnimationChoice(
      name: 'walk',
      playback: _playback(tilesPerSecond, walkSpeed),
    );
  }

  double _playback(double real, double nominal) {
    if (nominal <= 0) return 1;
    return (real / nominal).clamp(_rules.playbackMin, _rules.playbackMax);
  }
}
