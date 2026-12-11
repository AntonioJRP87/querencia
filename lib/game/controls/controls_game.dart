import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/widgets.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/features/camera/domain/entities/camera_view.dart';
import 'package:querencia/features/camera/domain/services/camera_bounds.dart';
import 'package:querencia/features/camera/domain/services/camera_follow.dart';
import 'package:querencia/features/controls/domain/entities/action_candidate.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/follower_plan.dart';
import 'package:querencia/features/controls/domain/entities/footprint.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/entities/map_path.dart';
import 'package:querencia/features/controls/domain/entities/movement_state.dart';
import 'package:querencia/features/controls/domain/entities/path_failures.dart';
import 'package:querencia/features/controls/domain/entities/route_step.dart';
import 'package:querencia/features/controls/domain/entities/target_state.dart';
import 'package:querencia/features/controls/domain/entities/touch_event.dart';
import 'package:querencia/features/controls/domain/services/facing_model.dart';
import 'package:querencia/features/controls/domain/services/follower_planner.dart';
import 'package:querencia/features/controls/domain/services/joystick_model.dart';
import 'package:querencia/features/controls/domain/services/movement_mapper.dart';
import 'package:querencia/features/controls/domain/services/navigation_grid.dart';
import 'package:querencia/features/controls/domain/services/route_follower.dart';
import 'package:querencia/features/controls/domain/services/touch_classifier.dart';
import 'package:querencia/features/controls/domain/usecases/find_action_target.dart';
import 'package:querencia/features/controls/domain/usecases/find_path.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/usecases/move_on_map.dart';
import 'package:querencia/features/world_scene/domain/entities/world_scene.dart';
import 'package:querencia/features/world_scene/domain/services/animal_depth.dart';
import 'package:querencia/features/world_scene/domain/services/hen_brain.dart';
import 'package:querencia/features/world_scene/domain/services/scene_placement.dart';
import 'package:querencia/features/world_scene/domain/usecases/load_world_scene.dart';
import 'package:querencia/game/art/animal_actor.dart';
import 'package:querencia/game/art/art_bundle.dart';
import 'package:querencia/game/controls/action_controller.dart';
import 'package:querencia/game/controls/components/contour_target.dart';
import 'package:querencia/game/controls/components/destination_marker.dart';
import 'package:querencia/game/controls/components/dog_test_component.dart';
import 'package:querencia/game/controls/components/floating_joystick_component.dart';
import 'package:querencia/game/controls/components/ground_actor_component.dart';
import 'package:querencia/game/controls/components/player_test_component.dart';
import 'package:querencia/game/map/map_scene_game.dart';
import 'package:querencia/game/measure/frame_probe.dart';
import 'package:querencia/game/measure/scene_stats.dart';
import 'package:querencia/game/scene/grid_hen_surroundings.dart';
import 'package:querencia/game/scene/hen_component.dart';

/// The game of the controls: the big test map, with a test player that the
/// finger moves in two ways, a test dog that follows it and a camera that
/// follows the two.
///
/// - **The floating joystick.** A finger that holds or is dragged in the lower
///   half of the side of the joystick makes it appear where it went down, and
///   the player walks or runs in the direction of the finger.
/// - **Tap to go.** A short tap anywhere on the ground makes the player walk
///   there by the shortest way, round the blocked zones, with a mark on the
///   destination until it arrives.
///
/// The dog stays between 2 and 3 tiles of the player and has no behaviour of
/// its own. The camera goes after a point between the player and the dog, with
/// a delay, keeps both in the central zone of the screen and does not show
/// beyond the map.
///
/// The last gesture wins: the joystick cancels a route and a new tap replaces
/// it. Only one finger is followed at a time, and when the app goes to the
/// background the player stops. A tap outside the map is ignored and one that
/// has no way to go is only recorded.
///
/// What the fingers mean, the speeds, the paths and the collisions are decided
/// by the domain (the touch classifier, the movement mapper, the use cases);
/// the game only joins them to the frames, the pointers and the components. It
/// does not read the clock: it gets the time of each frame.
class ControlsGame extends MapSceneGame {
  /// Creates the game for [setup]. The file of the map and its images are read
  /// from [bundle] (the one of the app if it is null).
  ///
  /// The player moves with the given `MoveOnMap` and the paths come from the
  /// given `FindPath` (the one of the rules of the controls if it is null).
  /// Things that are not as they should be are recorded with the logger. The
  /// joystick starts on the side that is given and stays inside [safeInsets] of
  /// the canvas.
  ControlsGame({
    required this.setup,
    super.bundle,
    super.worldTime,
    this._moveOnMap = const MoveOnMap(),
    FindPath? findPath,
    FindActionTarget? findActionTarget,
    this._logger,
    this._joystickSide = JoystickSide.left,
    this._actionTexts = const {},
    this._art,
    this._scene,
    this.probe,
    this._devicePixelRatio = 1,
    this.safeInsets = const EdgeInsets.symmetric(
      horizontal: AppSpacing.safeHorizontal,
      vertical: AppSpacing.safeVertical,
    ),
  }) : _findPath = findPath ?? FindPath(setup.controls),
       _findTarget = findActionTarget ?? FindActionTarget(setup.action),
       _classifier = TouchClassifier(setup.controls),
       _model = JoystickModel(setup.controls),
       _mapper = MovementMapper(
         controls: setup.controls,
         mapRules: setup.map.rules,
       ),
       super(map: setup.map);

  /// What the game was given: the map and the rules.
  final ControlsSetup setup;

  /// How far from the sides of the canvas the joystick stays.
  final EdgeInsets safeInsets;

  final MoveOnMap _moveOnMap;
  final FindPath _findPath;
  final FindActionTarget _findTarget;
  final AppLogger? _logger;
  final ArtBundle? _art;
  final WorldSceneSetup? _scene;
  final double _devicePixelRatio;
  final TouchClassifier _classifier;
  final JoystickModel _model;
  final MovementMapper _mapper;
  Map<String, String> _actionTexts;
  final RouteFollower _follower = const RouteFollower();
  late final CameraFollow _cameraFollow = CameraFollow(setup.camera);
  late final FollowerPlanner _planner = FollowerPlanner(setup.controls);
  late final NavigationGrid _grid = NavigationGrid.forMap(
    setup.map,
    setup.controls,
  );

  // What the camera shows, and the limit that it cannot go beyond.
  CameraBounds? _cameraBounds;
  CameraView? _view;

  // The way that the dog follows, the time since it was worked out, and what
  // is going on with its moves (as for the player, one at a time).
  List<MapPoint>? _dogRoute;
  Duration _dogSincePath = Duration.zero;
  Duration _dogCarry = Duration.zero;
  bool _dogBusy = false;
  int _dogGeneration = 0;

  JoystickSide _joystickSide;
  bool _ready = false;

  /// The player: the real one if the game was given its art (the dev flavor
  /// has it), and the capsule of the test otherwise.
  late final GroundActorComponent player;

  /// The dog, which follows the player: the real one if the game was given
  /// the art, and the test one if not.
  late final GroundActorComponent dog;

  /// What measures the frames, if the game is being measured (dev tool).
  final FrameProbe? probe;

  final List<HenComponent> _hens = [];
  bool _hasActors = false;
  int? _pendingHens;

  /// What the game says about itself (animals, frames, memory of the atlases),
  /// renewed every half second.
  final ValueNotifier<SceneStats> stats = ValueNotifier(SceneStats.empty);
  double _statsTime = 0;
  int _statsFrames = 0;

  /// Seconds between two renewals of [stats].
  static const double statsEverySeconds = 0.5;

  /// The hens that wander on the map (none without the art and a scene).
  List<HenComponent> get hens => List.unmodifiable(_hens);

  /// The mark of the destination of a route.
  late final DestinationMarker marker;

  /// The floating joystick, over the world.
  late final FloatingJoystickComponent joystick;

  /// The action button and its contour (see [ActionController]).
  late final ActionController action;

  /// The direction that the player faces.
  late final FacingModel facing;

  // The object of the map that the route being walked goes to, if the player
  // tapped one: when the route ends there, the player turns towards it.
  MapObject? _routeObject;

  // The objects of the map that have an action, worked out once, and what the
  // last search for the target left. As for the moves, one search at a time:
  // the time of the frames that pass meanwhile is added to the next one.
  List<ActionCandidate> _objectCandidates = const [];
  ActionDefinition? _dogAction;
  late TargetState _targetState;
  bool _targetBusy = false;
  Duration _targetCarry = Duration.zero;

  // The points of the route that are still to be walked, or null.
  List<MapPoint>? _route;
  MovementState _state = MovementState.idle;

  // Each gesture that decides over the others (the joystick, a cancel) makes a
  // new generation, so that what was asked before it is dropped.
  int _gesture = 0;

  // A move is a use case that answers later: only one at a time, and the time
  // of the frames that pass meanwhile is added to the next one.
  bool _busy = false;
  Duration _carry = Duration.zero;
  Duration _stuck = Duration.zero;
  int _working = 0;

  /// The side of the screen where the joystick is.
  JoystickSide get joystickSide => _joystickSide;

  set joystickSide(JoystickSide value) {
    _joystickSide = value;
    if (!_ready) return;
    joystick.side = value;
    // The button goes to the other corner; a press in progress is dropped.
    action.layout(value, _safeArea(size));
  }

  /// The translated texts of the actions, by key. A new language gives new
  /// ones and the button shows them at once.
  // ignore: avoid_setters_without_getters
  set actionTexts(Map<String, String> value) {
    _actionTexts = value;
    if (_ready) action.setTexts(value);
  }

  /// How the player is moving: idle, walking or running. It is a piece of data
  /// of its own, so the energy that running will cost can read it later
  /// without knowing about the joystick.
  MovementState get movementState => _state;

  /// Whether the player is walking a route.
  bool get hasRoute => _route != null && _route!.isNotEmpty;

  @override
  Future<void> onSceneLoaded() async {
    // Without a start point, the player begins in the middle of the map.
    final start =
        map.start ??
        MapPoint(x: map.widthInTiles / 2, y: map.heightInTiles / 2);
    final playerArt = _art;
    player = playerArt != null && playerArt.has(playerArtId)
        ? AnimalActor(
            id: playerArtId,
            art: playerArt,
            controls: setup.controls,
            projection: projection,
            base: start,
            order: map.objects.length,
            devicePixelRatio: _devicePixelRatio,
          )
        : PlayerTestComponent(
            base: start,
            rules: map.rules,
            projection: projection,
            order: map.objects.length,
          );
    marker = DestinationMarker(rules: map.rules, projection: projection);
    // It starts in the middle of the band where it stays, near the player.
    final rest = (setup.controls.dogMinTiles + setup.controls.dogMaxTiles) / 2;
    final dogBase =
        _grid.nearestFreePoint(MapPoint(x: start.x + rest, y: start.y)) ??
        start;
    final art = _art;
    dog = art == null
        ? DogTestComponent(
            base: dogBase,
            rules: map.rules,
            projection: projection,
            order: map.objects.length + 1,
          )
        : AnimalActor(
            id: dogCandidateId,
            art: art,
            controls: setup.controls,
            projection: projection,
            base: dogBase,
            order: map.objects.length + 1,
            devicePixelRatio: _devicePixelRatio,
          );
    await world.addAll([player, dog, marker]);
    _hasActors = true;
    if (_art != null && _scene != null) {
      await setHenCount(_pendingHens ?? _scene.scene.henCount);
    }

    final zone = map.walkable;
    _cameraBounds = zone == null ? null : CameraBounds.forZone(zone, map.rules);

    joystick = FloatingJoystickComponent(
      model: _model,
      side: _joystickSide,
      safeArea: _safeArea(size),
    );
    await camera.viewport.add(joystick);

    facing = FacingModel.facingDown(
      projection: projection,
      minTilt: setup.action.facingMinTilt,
    );
    action = ActionController(
      rules: setup.action,
      texts: _actionTexts,
      logger: _logger,
    )..layout(_joystickSide, _safeArea(size));
    await camera.viewport.add(action.button);
    await world.add(action.contour);

    _targetState = TargetState.initial(
      Duration(milliseconds: setup.action.minSwitchMilliseconds),
    );
    _dogAction = setup.action.actionFor(_dogObjectName);
    _objectCandidates = [
      for (final component in objectComponents) ?_candidateOf(component.object),
    ];
    _ready = true;
  }

  ScreenRect _safeArea(Vector2 canvas) => ScreenRect(
    left: safeInsets.left,
    top: safeInsets.top,
    right: canvas.x - safeInsets.right,
    bottom: canvas.y - safeInsets.bottom,
  );

  @override
  void placeCamera(Vector2 canvas) {
    final zoom = setup.camera.zoom;
    camera.viewfinder.zoom = zoom;
    if (!_ready) return;
    joystick.layout(_safeArea(canvas));
    // A new size or orientation: the button is laid out again and a press in
    // progress is cancelled, with nothing in the log.
    action.layout(_joystickSide, _safeArea(canvas));

    final width = canvas.x / zoom;
    final height = canvas.y / zoom;
    final view = _view;
    _view = view == null
        // When it opens the camera is already on its point.
        ? _cameraFollow.start(
            width: width,
            height: height,
            player: projection.toScreen(player.base),
            dog: projection.toScreen(dog.base),
            bounds: _cameraBounds,
          )
        // When the canvas changes it shows more or less of the map, and the
        // limits are applied again at once.
        : _cameraFollow.step(
            view: view.copyWith(width: width, height: height),
            player: projection.toScreen(player.base),
            dog: projection.toScreen(dog.base),
            bounds: _cameraBounds,
            dt: 0,
          );
    _putCamera();
  }

  void _putCamera() {
    final centre = _view!.center;
    camera.viewfinder.position = Vector2(centre.x, centre.y);
  }

  /// Waits until every move and every path that is being worked out has ended.
  /// It is for the tests, which drive the time by hand.
  Future<void> settled() async {
    while (_working > 0) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  // ----------------------------------------------------------------- target

  /// The name that the rules give to the dog (it is not an object of the map).
  static const String _dogObjectName = 'perro';

  /// The id of the dog among the candidates.
  static const String dogCandidateId = 'dog';

  /// The id of the art of the player in `animal_art.json`.
  static const String playerArtId = 'player';

  ActionCandidate? _candidateOf(MapObject object) {
    final definition = setup.action.actionFor(object.name);
    if (definition == null) return null;
    return ActionCandidate(
      id: '${object.id}',
      definition: definition,
      footprint: _footprintOf(object),
      depth: projection.toScreen(object.base).y,
    );
  }

  /// The objects that have an action, and the dog where it is now.
  List<ActionCandidate> _candidates() {
    final dogAction = _dogAction;
    return [
      ..._objectCandidates,
      if (dogAction != null)
        ActionCandidate(
          id: dogCandidateId,
          definition: dogAction,
          footprint: Footprint.circle(
            centre: dog.base,
            radius: setup.action.footprintRadiusTiles,
          ),
          depth: projection.toScreen(dog.base).y,
        ),
    ];
  }

  /// The component whose silhouette the contour goes round for [id].
  ContourTarget? _silhouetteOf(String id) {
    if (id == dogCandidateId) return dog;
    for (final component in objectComponents) {
      if ('${component.object.id}' == id) return component;
    }
    return null;
  }

  /// Looks for the target of the action with what the frame gives. The button
  /// and the contour are changed together when the answer comes.
  void _updateTarget(Duration time) {
    if (time <= Duration.zero) return;
    if (_targetBusy) {
      _targetCarry += time;
      return;
    }
    final spent = time + _targetCarry;
    _targetCarry = Duration.zero;
    _targetBusy = true;
    _working++;
    final params = FindActionTargetParams(
      player: player.base,
      facing: facing.facing,
      candidates: _candidates(),
      state: _targetState,
      elapsed: spent,
    );
    unawaited(() async {
      try {
        final result = await _findTarget(params);
        result.match(
          (failure) => _logger?.error(
            'The target of the action could not be found',
            error: failure,
          ),
          (found) {
            _targetState = found.state;
            final target = found.target;
            if (target?.id == action.target?.id) return;
            action.setTarget(
              target,
              target == null ? null : _silhouetteOf(target.id),
            );
          },
        );
      } finally {
        _targetBusy = false;
        _working--;
      }
    }());
  }

  // ---------------------------------------------------------------- fingers

  /// The finger [id] went down at [canvasPosition], in logical pixels of the
  /// canvas.
  ///
  /// Fingers that come before the game is loaded (there is nothing to move
  /// yet) are ignored.
  void pointerDown(int id, Vector2 canvasPosition) {
    if (!_ready) return;
    final position = ScreenPoint(x: canvasPosition.x, y: canvasPosition.y);
    _handle(
      _classifier.down(
        id: id,
        position: position,
        inHole: action.contains(position, _joystickSide, _safeArea(size)),
        inZone: _model.isInZone(
          position,
          _joystickSide,
          canvasWidth: size.x,
          canvasHeight: size.y,
        ),
      ),
    );
  }

  /// The finger [id] moved to [canvasPosition].
  void pointerMove(int id, Vector2 canvasPosition) {
    if (!_ready) return;
    _handle(
      _classifier.move(
        id: id,
        position: ScreenPoint(x: canvasPosition.x, y: canvasPosition.y),
      ),
    );
  }

  /// The finger [id] was lifted.
  void pointerUp(int id) {
    if (!_ready) return;
    _handle(_classifier.up(id));
  }

  /// The system took the touch: the player stops and everything about the
  /// fingers is forgotten.
  void pointerCancel() => _stopEverything();

  /// The app goes to the background, and the player stops: nothing is left
  /// pressed, no route is walked and no mark is shown.
  @override
  void lifecycleStateChange(AppLifecycleState state) {
    super.lifecycleStateChange(state);
    if (state != AppLifecycleState.resumed) _stopEverything();
    _holdAnimals(state != AppLifecycleState.resumed);
  }

  // The animations do not advance in the background (RF-6), and what the
  // animals moved while nobody followed them is not taken for a speed.
  void _holdAnimals(bool held) {
    if (!_ready) return;
    for (final animal in [?_playerActor, ..._animals]) {
      animal.paused = held;
      if (!held) animal.resetMotion();
    }
    // A hen that comes back starts again by resting.
    if (held) return;
    for (final hen in _hens) {
      hen.resume();
    }
  }

  void _stopEverything() {
    _gesture++;
    _classifier.cancel();
    _carry = Duration.zero;
    if (_ready) action.cancel();
    _state = MovementState.idle;
    if (_ready) {
      joystick.release();
      _cancelRoute();
      // The dog goes on from where it is when the app comes back.
      _dogGeneration++;
      _dogRoute = null;
      _dogCarry = Duration.zero;
      _planner.reset();
    }
  }

  void _handle(TouchEvent? event) {
    switch (event) {
      case null:
        break;
      case JoystickShown(:final origin, :final offset):
        // The last gesture wins: a route that was being walked is cancelled in
        // this same frame, and what was asked before is dropped.
        _gesture++;
        _cancelRoute();
        joystick.show(origin: origin, offset: offset);
      case JoystickMoved(:final offset):
        joystick.move(offset: offset);
      case JoystickReleased():
        joystick.release();
        _state = MovementState.idle;
      case ShortTap(:final position):
        _tapOnCanvas(position);
      case InterfaceDown(:final id):
        action.down(id);
      case InterfaceMoved(:final id, :final position):
        action.moved(id, position);
      case InterfaceUp(:final id, :final position):
        action.up(id, position);
      case TouchIgnored():
        break;
    }
  }

  // ------------------------------------------------------------ tap to go

  void _tapOnCanvas(ScreenPoint canvas) {
    final world = camera.globalToLocal(Vector2(canvas.x, canvas.y));
    final tapped = projection.toMap(ScreenPoint(x: world.x, y: world.y));
    final object = _objectAt(world);
    unawaited(tapToGo(tapped, objectBase: object?.base, object: object));
  }

  /// The object of the map whose image is at [world], the one that is nearest
  /// to the camera if there are several; null if none is there.
  MapObject? _objectAt(Vector2 world) {
    final hits = objectComponents.where((c) => c.containsPoint(world)).toList()
      ..sort((a, b) => b.priority.compareTo(a.priority));
    return hits.isEmpty ? null : hits.first.object;
  }

  /// The ground that [object] takes, for the player to turn towards it: the
  /// polygon of its collision, or a circle round its base.
  Footprint _footprintOf(MapObject object) {
    final shape = object.footprint;
    if (shape != null && shape.points.isNotEmpty) {
      return Footprint.polygon(points: shape.points);
    }
    return Footprint.circle(
      centre: object.base,
      radius: setup.action.footprintRadiusTiles,
    );
  }

  /// Takes the player to [tapped], in tiles, by the shortest way.
  ///
  /// If [objectBase] is given, an object of the map was touched and the player
  /// goes beside it. A place outside the map is ignored (the route that was
  /// being walked goes on); one with no way is recorded and nothing changes.
  /// A new route replaces the one that was being walked. When the route ends
  /// on the object, the player turns towards it ([object] is looked for by
  /// [objectBase] if it is not given).
  Future<void> tapToGo(
    MapPoint tapped, {
    MapPoint? objectBase,
    MapObject? object,
  }) async {
    _working++;
    try {
      final generation = _gesture;
      final result = await _findPath(
        FindPathParams(
          map: map,
          from: player.base,
          tapped: tapped,
          tappedObjectBase: objectBase,
        ),
      );
      // A gesture that came after has decided already.
      if (generation != _gesture) return;
      final target =
          object ??
          (objectBase == null
              ? null
              : map.objects.where((o) => o.base == objectBase).firstOrNull);
      result.match(
        (failure) {
          switch (failure) {
            case OutsideMapFailure():
              break;
            case NoPathFailure():
              _logger?.info(
                'The player has no path to $tapped: ${failure.message}',
              );
            default:
              _logger?.error(
                'The path to $tapped could not be found',
                error: failure,
              );
          }
        },
        (path) => _startRoute(path, target),
      );
    } finally {
      _working--;
    }
  }

  void _startRoute(MapPath path, MapObject? object) {
    _stuck = Duration.zero;
    if (path.waypoints.isEmpty) {
      // The player is already there: it turns towards the object, if any.
      _cancelRoute();
      if (object != null) _turnTowards(object);
      return;
    }
    _route = List.of(path.waypoints);
    _routeObject = object;
    marker.placeAt(path.destination);
  }

  void _turnTowards(MapObject object) =>
      facing.arrivedAt(base: player.base, footprint: _footprintOf(object));

  void _cancelRoute() {
    _route = null;
    _routeObject = null;
    _stuck = Duration.zero;
    marker.clear();
  }

  void _finishRoute() {
    _cancelRoute();
    _state = MovementState.idle;
  }

  // ----------------------------------------------------------------- frames

  @override
  void update(double dt) {
    probe?.beginUpdate();
    if (_ready) {
      final time = Duration(
        microseconds: (dt * Duration.microsecondsPerSecond).round(),
      );
      _handle(_classifier.tick(time));
      _advancePlayer(time);
      _advanceDog(time);
      _updateTarget(time);
      _followWithCamera(dt);
      _cullAnimals();
      _rankAnimals();
      _countFrame(dt);
    }
    super.update(dt);
    probe
      ?..endUpdate()
      ..advance(dt);
  }

  @override
  void render(Canvas canvas) {
    probe?.beginRender();
    super.render(canvas);
    probe?.endRender();
  }

  void _advancePlayer(Duration time) {
    if (time <= Duration.zero) return;
    if (_busy) {
      _carry += time;
      return;
    }
    final spent = time + _carry;
    _carry = Duration.zero;
    final base = player.base;
    final route = _route;

    if (joystick.isShown) {
      final command = _mapper.commandFor(joystick.reading);
      _state = command.state;
      if (command.state == MovementState.idle) return;
      final step = _mapper.displacement(command, spent);
      _move(
        target: MapPoint(x: base.x + step.x, y: base.y + step.y),
        spent: spent,
        joystickTilt: joystick.reading.tilt,
      );
    } else if (route != null && route.isNotEmpty) {
      _state = MovementState.walking;
      final step = _follower.advance(
        position: base,
        waypoints: route,
        distance: _mapper.walkDistance(
          from: base,
          towards: route.first,
          dt: spent,
        ),
      );
      _move(target: step.target, spent: spent, along: step);
    } else {
      _state = MovementState.idle;
    }
  }

  /// Asks the player to go to [target]. If it is a step of a route, [along] is
  /// that step: it is what is left of the route once the target is reached.
  void _move({
    required MapPoint target,
    required Duration spent,
    RouteStep? along,
    double? joystickTilt,
  }) {
    _busy = true;
    _working++;
    final routeAtStart = _route;
    unawaited(() async {
      try {
        final result = await _moveOnMap(
          MoveParams(map: map, from: player.base, to: target),
        );
        result.match(
          (failure) {
            _logger?.error('The player cannot move', error: failure);
            if (along != null && identical(_route, routeAtStart)) {
              _cancelRoute();
            }
          },
          (end) {
            final moved = _distance(end, player.base);
            // The direction that the player faces is the one of what it
            // really moved, not of what was asked.
            facing.moved(
              from: player.base,
              to: end,
              joystickTilt: joystickTilt,
            );
            player.base = end;
            // The joystick or another route took over while it was moving.
            if (along == null || !identical(_route, routeAtStart)) return;
            _progress(along, end, target, moved, spent);
          },
        );
      } finally {
        _busy = false;
        _working--;
      }
    }());
  }

  /// What a step of the route came to: the point was reached and the route
  /// goes on (or is over), or the player was stopped by something and gives up
  /// the route if it makes no progress for the time of the rules.
  void _progress(
    RouteStep step,
    MapPoint end,
    MapPoint target,
    double moved,
    Duration spent,
  ) {
    if (_distance(end, target) < 1e-6) {
      _stuck = Duration.zero;
      if (step.arrived) {
        final object = _routeObject;
        _finishRoute();
        if (object != null) _turnTowards(object);
      } else {
        _route = step.remaining;
      }
    } else if (moved > 1e-6) {
      _stuck = Duration.zero;
    } else {
      _stuck += spent;
      final limit = Duration(
        microseconds:
            (setup.controls.stuckSeconds * Duration.microsecondsPerSecond)
                .round(),
      );
      if (_stuck >= limit) {
        _logger?.error(
          'The player gave up the route: it made no progress for '
          '${setup.controls.stuckSeconds} s',
        );
        _finishRoute();
      }
    }
  }

  // -------------------------------------------------------------------- dog

  /// The dog stays while it is between 2 and 3 tiles of the player. When it is
  /// out of that band it asks for the path to where it should be, no more than
  /// once for every `dogRepathSeconds`, and walks it at its own speed.
  void _advanceDog(Duration time) {
    if (time <= Duration.zero) return;
    _dogSincePath += time;
    if (_dogBusy) {
      _dogCarry += time;
      return;
    }
    final spent = time + _dogCarry;
    _dogCarry = Duration.zero;

    final plan = _planner.plan(
      dog: dog.base,
      player: player.base,
      grid: _grid,
    );
    switch (plan) {
      case FollowerStay():
        _dogGeneration++;
        _dogRoute = null;
        // The next time it has to go, it asks at once.
        _dogSincePath = _repathEvery;
      case FollowerGoTo(:final goal):
        if (_dogRoute == null || _dogSincePath >= _repathEvery) {
          _askDogPath(goal);
        }
        final route = _dogRoute;
        if (route == null || route.isEmpty) return;
        final step = _follower.advance(
          position: dog.base,
          waypoints: route,
          distance: _mapper.stepDistance(
            tilesPerSecond: setup.controls.dogTilesPerSecond,
            from: dog.base,
            towards: route.first,
            dt: spent,
          ),
        );
        _moveDog(step);
    }
  }

  Duration get _repathEvery => Duration(
    microseconds:
        (setup.controls.dogRepathSeconds * Duration.microsecondsPerSecond)
            .round(),
  );

  void _askDogPath(MapPoint goal) {
    _dogSincePath = Duration.zero;
    final generation = _dogGeneration;
    _working++;
    unawaited(() async {
      try {
        final result = await _findPath(
          FindPathParams(map: map, from: dog.base, tapped: goal),
        );
        // The dog is where it should be now, or the app stopped meanwhile.
        if (generation != _dogGeneration) return;
        _dogRoute = result.match(
          (_) => null,
          (path) => List.of(path.waypoints),
        );
      } finally {
        _working--;
      }
    }());
  }

  void _moveDog(RouteStep step) {
    _dogBusy = true;
    _working++;
    final routeAtStart = _dogRoute;
    unawaited(() async {
      try {
        final result = await _moveOnMap(
          MoveParams(map: map, from: dog.base, to: step.target),
        );
        result.match((failure) => _dogRoute = null, (end) {
          dog.base = end;
          // A new path came in meanwhile, which has its own steps.
          if (!identical(_dogRoute, routeAtStart)) return;
          if (_distance(end, step.target) < 1e-6) {
            _dogRoute = step.arrived ? null : step.remaining;
          }
        });
      } finally {
        _dogBusy = false;
        _working--;
      }
    }());
  }

  // ------------------------------------------------------------------- stats

  void _countFrame(double dt) {
    if (dt <= 0) return;
    _statsTime += dt;
    _statsFrames++;
    if (_statsTime < statsEverySeconds) return;
    final animals = _animals.toList();
    stats.value = SceneStats(
      visible: animals.where((animal) => !animal.culled).length,
      total: animals.length,
      fps: _statsFrames / _statsTime,
      frameMillis: _statsTime / _statsFrames * 1000,
      textureBytes: _art?.atlases.bytes ?? 0,
    );
    _statsTime = 0;
    _statsFrames = 0;
  }

  // ------------------------------------------------------------------- hens

  /// Puts [count] hens on the map, from 0 to [SceneSpec.maxHens], instead of
  /// the ones there were, and gives how many there was room for.
  ///
  /// They stand on free cells, apart from each other, from the player and
  /// from the dog, in places that depend only on the seed of the scene. The
  /// game must have the art and a scene. A [count] out of range is a
  /// programming error ([ArgumentError]); not having room for all of them is
  /// recorded in the log. Before the game has loaded there is nothing to place
  /// them by: the number is kept for when it has, and this gives 0.
  Future<int> setHenCount(int count) => _placeHens(count);

  /// How far from the player the animals of a scene to measure are put, in
  /// tiles: close enough for the camera to show all of them.
  static const double measurementRadiusTiles = 2.5;

  /// Puts the animals of a scene to measure (RF-25): the dog and
  /// `animals - 1` hens, from 1 to 30, all within [measurementRadiusTiles] of
  /// the player so that the camera shows them. It gives how many hens there
  /// was room for, plus the dog.
  Future<int> setMeasurementScene(int animals) async {
    if (animals < 1 || animals > SceneSpec.maxHens + 1) {
      throw ArgumentError.value(
        animals,
        'animals',
        'must be from 1 to ${SceneSpec.maxHens + 1}',
      );
    }
    final hens = await _placeHens(animals - 1, near: true);
    return hens + 1;
  }

  Future<int> _placeHens(int count, {bool near = false}) async {
    final art = _art;
    final scene = _scene;
    if (art == null || scene == null) {
      throw StateError('The hens need the art and a scene.');
    }
    if (count < 0 || count > SceneSpec.maxHens) {
      throw ArgumentError.value(
        count,
        'count',
        'must be from 0 to ${SceneSpec.maxHens}',
      );
    }
    if (!_hasActors) {
      _pendingHens = count;
      return 0;
    }
    for (final hen in _hens) {
      hen.removeFromParent();
    }
    _hens.clear();

    final placed = const ScenePlacement().place(
      grid: _grid,
      count: count,
      seed: scene.scene.seed,
      separationTiles: scene.hen.separationTiles,
      occupied: [player.base, dog.base],
      around: near ? player.base : null,
      radiusTiles: near ? measurementRadiusTiles : null,
    );
    if (!placed.complete) {
      _logger?.error(
        'There was room for ${placed.points.length} of $count hens',
      );
    }
    final surroundings = GridHenSurroundings(_grid);
    for (var i = 0; i < placed.points.length; i++) {
      _hens.add(
        HenComponent(
          art: art,
          controls: setup.controls,
          projection: projection,
          base: placed.points[i],
          order: map.objects.length + 2,
          tag: 'hen-$i',
          brain: HenBrain(
            scene.hen,
            math.Random(scene.scene.seed * 1000 + i),
          ),
          surroundings: surroundings,
          devicePixelRatio: _devicePixelRatio,
        ),
      );
    }
    await world.addAll(_hens);
    return _hens.length;
  }

  /// The player, if it is the real one: it is not one of the animals that are
  /// counted, but it is held with them and goes by the same rules of depth.
  AnimalActor? get _playerActor {
    final actor = player;
    return actor is AnimalActor ? actor : null;
  }

  /// The animals with art: the dog, if it is the real one, and the hens.
  Iterable<AnimalActor> get _animals sync* {
    final animal = dog;
    if (animal is AnimalActor) yield animal;
    yield* _hens;
  }

  // Animals at the same height tie: the one more to the left goes behind, and
  // then the one with the lower tag (RF-8).
  void _rankAnimals() {
    final animals = [?_playerActor, ..._animals];
    if (animals.length < 2) return;
    final ranks = const AnimalDepth().tieRanks([
      for (final animal in animals)
        DepthEntry(id: animal.tag, base: animal.base),
    ]);
    for (final animal in animals) {
      animal.tieRank = ranks[animal.tag]!;
    }
  }

  // ------------------------------------------------------------------ camera

  // The animals out of the view, with a margin of the rules, are not drawn;
  // their logic goes on (RF-9).
  void _cullAnimals() {
    final view = _view;
    final art = _art;
    if (view == null || art == null) return;
    final area = Rect.fromCenter(
      center: Offset(view.center.x, view.center.y),
      width: view.width,
      height: view.height,
    );
    final margin = art.rules.cullMarginTiles * map.rules.tileWidth;
    var visible = 0;
    var total = 0;
    for (final animal in _animals) {
      animal.cull(area, marginPx: margin);
      total++;
      if (!animal.culled) visible++;
    }
    probe?.recordVisible(visible: visible, total: total);
  }

  void _followWithCamera(double dt) {
    final view = _view;
    if (view == null) return;
    _view = _cameraFollow.step(
      view: view,
      player: projection.toScreen(player.base),
      dog: projection.toScreen(dog.base),
      bounds: _cameraBounds,
      dt: dt,
    );
    _putCamera();
  }

  double _distance(MapPoint a, MapPoint b) {
    final dx = a.x - b.x;
    final dy = a.y - b.y;
    return math.sqrt(dx * dx + dy * dy);
  }
}
