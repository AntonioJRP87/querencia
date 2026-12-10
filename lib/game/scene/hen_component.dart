import 'dart:math' as math;

import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/world_scene/domain/entities/hen_action.dart';
import 'package:querencia/features/world_scene/domain/services/hen_brain.dart';
import 'package:querencia/features/world_scene/domain/services/hen_surroundings.dart';
import 'package:querencia/game/art/animal_actor.dart';

/// A hen that wanders by itself (spec 008, RF-17, RF-18).
///
/// The [HenBrain] of the domain decides what it does (rest, walk to a point
/// or eat) with the time of the engine and what its surroundings say about
/// the ground; this component only does it: it walks in a straight line to
/// the point at its walking speed, with no search of paths, and shows `eat`
/// while it eats. The animation and the direction come from how it moves, as
/// for any other animal ([AnimalActor]).
class HenComponent extends AnimalActor {
  /// Creates the hen number `tag` of the art with its base at `base`.
  ///
  /// It walks at the speed that `animal_art.json` gives to its `walk`.
  HenComponent({
    required super.art,
    required super.controls,
    required super.projection,
    required super.base,
    required super.order,
    required super.tag,
    required this.brain,
    required this._surroundings,
    super.devicePixelRatio,
  }) : _walkTilesPerSecond = art
           .asset(henId)
           .art
           .animations['walk']!
           .resolve(
             controls,
           ),
       super(id: henId);

  /// The id of the hen in `animal_art.json`.
  static const String henId = 'hen';

  /// What decides what the hen does.
  final HenBrain brain;

  final HenSurroundings _surroundings;
  final double _walkTilesPerSecond;

  /// The app is back: the hen starts again by resting, so that it does not
  /// go on with what it was doing when the time stopped (RF-6).
  void resume() {
    paused = false;
    brain.resetTimers();
    restAnimation = null;
    resetMotion();
  }

  @override
  void update(double dt) {
    if (!paused && dt > 0) _act(dt);
    super.update(dt);
  }

  void _act(double dt) {
    final action = brain.step(
      Duration(microseconds: (dt * Duration.microsecondsPerSecond).round()),
      position: base,
      surroundings: _surroundings,
    );
    restAnimation = action.activity == HenActivity.eat ? 'eat' : null;
    final target = action.target;
    if (action.activity != HenActivity.walk || target == null) return;

    final dx = target.x - base.x;
    final dy = target.y - base.y;
    final left = math.sqrt(dx * dx + dy * dy);
    final step = _walkTilesPerSecond * dt;
    if (left <= step) {
      base = target;
    } else {
      base = MapPoint(
        x: base.x + dx / left * step,
        y: base.y + dy / left * step,
      );
    }
  }
}
