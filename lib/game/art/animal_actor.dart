import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_rules.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';
import 'package:querencia/features/animal_art/domain/services/animation_selector.dart';
import 'package:querencia/features/animal_art/domain/services/direction_selector.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/game/art/animal_sprite_component.dart';
import 'package:querencia/game/art/art_bundle.dart';
import 'package:querencia/game/art/ground_shadow_component.dart';
import 'package:querencia/game/controls/components/ground_actor_component.dart';

/// An animal of the game: its sprite and its shadow, and what makes them
/// follow what the animal does (spec 008, RF-4, RF-8, RF-9).
///
/// It does not decide where the animal goes: whoever moves it sets its [base].
/// From how the base changes it works out how fast and which way the animal
/// really goes, and with the domain it picks the direction and the animation
/// (RF-4, RF-10, RF-11). Its position is the point of the ground it stands
/// on, and it has no size: the pivot of the sprite is its origin. It goes in
/// the world with the depth of its base (RF-8); its shadow is another
/// component of the world, under every actor, that goes in and out with it.
class AnimalActor extends GroundActorComponent {
  /// Creates the animal [id] of [art] with its base at [base].
  ///
  /// The controls give the nominal speeds of the animations and [order] breaks
  /// a tie of depth with another object.
  AnimalActor({
    required this.id,
    required ArtBundle art,
    required this._controls,
    required super.projection,
    required super.base,
    required super.order,
    String? tag,
    double devicePixelRatio = 1,
  }) : tag = tag ?? id,
       _art = art.asset(id).art,
       _rules = art.rules,
       _directions = DirectionSelector(art.rules),
       _animations = AnimationSelector(art.rules),
       sprite = AnimalSpriteComponent(
         sheet: art.asset(id).sheet,
         atlases: art.atlases,
         devicePixelRatio: devicePixelRatio,
       ),
       bodyWidth = spriteBodyWidth(art.asset(id).sheet),
       super(anchor: Anchor.topLeft) {
    shadow = GroundShadowComponent(
      bodyWidth: bodyWidth,
      widthRatio: _rules.shadowWidthRatio,
      heightRatio: _rules.shadowHeightRatio,
      opacity: _rules.shadowOpacity,
    )..position = position;
    _windowStart = base;
    // The sprite has nothing to load: it is a child at once.
    // ignore: discarded_futures
    add(sprite);
  }

  /// The seconds over which the speed is worked out: the game moves an animal
  /// in steps, and over a shorter time a step that is late would look like a
  /// stop.
  static const double speedWindowSeconds = 0.2;

  /// The id of the animal in `animal_art.json`.
  final String id;

  /// What tells this animal from the others of the same kind (`hen-3`): the
  /// id of the art unless it is given another.
  final String tag;

  /// The animation that plays instead of `idle` while the animal does not
  /// move, or null for `idle`: a hen that eats.
  String? restAnimation;

  /// The frame of the animal.
  final AnimalSpriteComponent sprite;

  /// Width of the body in logical pixels, which the shadow is a part of.
  final double bodyWidth;

  /// The shadow on the ground, in the world (it is added with the actor).
  late final GroundShadowComponent shadow;

  final AnimalArt _art;
  final AnimalRules _rules;
  final ControlsRules _controls;
  final DirectionSelector _directions;
  final AnimationSelector _animations;

  AnimalFacing _facing = AnimalFacing.s;
  late MapPoint _windowStart;
  double _windowTime = 0;
  bool _culled = false;

  /// The animation that plays.
  String get animation => sprite.animation;

  /// The direction the animal faces.
  AnimalFacing get facing => _facing;

  /// Whether it is out of the view and so not drawn. Its logic goes on.
  bool get culled => _culled;

  /// Holds the animation while the game is in the background or paused.
  bool get paused => sprite.paused;

  set paused(bool value) => sprite.paused = value;

  @override
  set base(MapPoint value) {
    super.base = value;
    shadow.position = position;
  }

  @override
  void onMount() {
    super.onMount();
    // The shadow goes in the same world as the actor, so that it can be
    // under every other actor.
    // ignore: discarded_futures
    parent?.add(shadow);
  }

  @override
  void onRemove() {
    shadow.removeFromParent();
    super.onRemove();
  }

  /// Forgets the movement that was being measured: for when time went by
  /// without the animal being followed (the app was away), so that what it
  /// moved meanwhile is not taken for a speed.
  void resetMotion() {
    _windowStart = base;
    _windowTime = 0;
  }

  /// Decides whether the animal is drawn: it is if any part of its sprite is
  /// inside [view] made [marginPx] bigger on every side (RF-9).
  void cull(Rect view, {required double marginPx}) {
    final area = view.inflate(marginPx);
    final frame = sprite.currentFrame;
    const scale = logicalPixelsPerSpritePixel;
    final box = Rect.fromLTWH(
      position.x - frame.pivotTrimmed.x * scale,
      position.y - frame.pivotTrimmed.y * scale,
      frame.rect.width * scale,
      frame.rect.height * scale,
    );
    _culled = !area.overlaps(box) && !area.contains(position.toOffset());
    shadow.visible = !_culled;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (paused || dt <= 0) return;
    _windowTime += dt;
    if (_windowTime < speedWindowSeconds) return;
    _measureAndPose();
  }

  void _measureAndPose() {
    final from = _projectionOf(_windowStart);
    final to = _projectionOf(base);
    final tiles = math.sqrt(
      math.pow(base.x - _windowStart.x, 2) +
          math.pow(base.y - _windowStart.y, 2),
    );
    final speed = tiles / _windowTime;
    _facing = _directions.pick(
      previous: _facing,
      screenDx: to.dx - from.dx,
      screenDy: to.dy - from.dy,
      tilesPerSecond: speed,
    );
    final choice = _animations.pick(
      art: _art,
      controls: _controls,
      tilesPerSecond: speed,
    );
    final rest = restAnimation;
    sprite.pose(
      animation: choice.name == 'idle' && rest != null ? rest : choice.name,
      facing: _facing,
      playback: choice.playback,
    );
    resetMotion();
  }

  Offset _projectionOf(MapPoint point) {
    final screen = projection.toScreen(point);
    return Offset(screen.x, screen.y);
  }

  @override
  void render(Canvas canvas) {}

  @override
  void renderTree(Canvas canvas) {
    if (_culled) return;
    super.renderTree(canvas);
  }

  /// The silhouette of the sprite, for the contour of the target of the
  /// action: the frame in one colour, moved [outset] to every side.
  @override
  void paintSilhouette(
    Canvas canvas, {
    required double outset,
    required Color color,
  }) => sprite.paintSilhouette(canvas, outset: outset, color: color);
}

/// The width of the body of the animal of [sheet], in logical pixels: its
/// widest frame at rest. It is one number per animal, so that the shadow does
/// not change width with every frame.
double spriteBodyWidth(SpriteSheet sheet) {
  final animation = sheet.animations['idle'] ?? sheet.animations.values.first;
  var widest = 0;
  for (final frames in animation.frames.values) {
    for (final frame in frames) {
      widest = math.max(widest, frame.rect.width);
    }
  }
  return widest * logicalPixelsPerSpritePixel;
}
