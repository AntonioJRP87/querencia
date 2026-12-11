import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/usecases/move_on_map.dart';
import 'package:querencia/game/map/camera_fit.dart';
import 'package:querencia/game/map/components/test_object_component.dart';
import 'package:querencia/game/map/map_scene_game.dart';

/// The game of the test map: the whole map seen by a camera that fits it, and
/// an object that is dragged over it with the finger to try the order of
/// drawing and the collisions.
///
/// It is the game of the map of 12 × 12 (and of any map where the whole map is
/// to be seen). The ground and the objects are the ones of [MapSceneGame].
class MapGame extends MapSceneGame with DragCallbacks {
  /// Creates the game of [map]. The file and its images are read from the
  /// folder of the maps of the game through [bundle] (the one of the app if it
  /// is null). The test object moves with the given `MoveOnMap`.
  MapGame({
    required super.map,
    super.bundle,
    super.worldTime,
    this._moveOnMap = const MoveOnMap(),
  });

  final MoveOnMap _moveOnMap;

  /// The object that is dragged over the map.
  late final TestObjectComponent testObject;

  Future<void>? _moving;
  MapPoint? _pendingTarget;

  @override
  Future<void> onSceneLoaded() async {
    testObject = TestObjectComponent(
      // Without a start point, the object begins in the middle of the map.
      base:
          map.start ??
          MapPoint(x: map.widthInTiles / 2, y: map.heightInTiles / 2),
      rules: map.rules,
      projection: projection,
      order: map.objects.length,
    );
    await world.add(testObject);
  }

  /// Asks the test object to go to [target], in tiles. It stops at what blocks
  /// it, slides along it and stays inside the map.
  ///
  /// The move is asynchronous, so two never run at the same time: while one is
  /// in progress only the last target is kept, and it is tried when the move
  /// ends, from where the object is. The future ends when the object has
  /// stopped.
  Future<void> dragTestObjectTo(MapPoint target) {
    _pendingTarget = target;
    return _moving ??= _followTargets();
  }

  Future<void> _followTargets() async {
    try {
      while (_pendingTarget != null) {
        final target = _pendingTarget!;
        _pendingTarget = null;
        final result = await _moveOnMap(
          MoveParams(map: map, from: testObject.base, to: target),
        );
        // If the move is not possible the object stays where it was.
        result.match((_) {}, (end) => testObject.base = end);
      }
    } finally {
      _moving = null;
    }
  }

  // The finger, on the canvas. It is worked out by adding up the moves of the
  // drag, because the end position that Flame gives for an update goes one
  // step further than the finger.
  Vector2? _finger;

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    _finger = event.canvasPosition.clone();
    _dragTo(_finger!);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    final finger = _finger;
    if (finger == null) return;
    finger.add(event.canvasDelta);
    _dragTo(finger);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _finger = null;
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _finger = null;
  }

  void _dragTo(Vector2 canvasPosition) {
    final inTheWorld = camera.globalToLocal(canvasPosition);
    final target = projection.toMap(
      ScreenPoint(x: inTheWorld.x, y: inTheWorld.y),
    );
    // Not awaited: the use case answers by itself, and the game keeps drawing.
    unawaited(dragTestObjectTo(target));
  }

  @override
  void placeCamera(Vector2 canvas) {
    final rules = map.rules;
    final drawing = map.drawing;
    final fit = drawing != null
        ? fitDrawing(
            canvasWidth: canvas.x,
            canvasHeight: canvas.y,
            drawingWidth: drawing.width,
            drawingHeight: drawing.height,
          )
        : fitMap(
            canvasWidth: canvas.x,
            canvasHeight: canvas.y,
            widthInTiles: map.widthInTiles,
            heightInTiles: map.heightInTiles,
            tileWidth: rules.tileWidth.toDouble(),
            tileHeight: rules.tileHeight.toDouble(),
          );
    camera.viewfinder
      ..zoom = fit.zoom
      ..position = Vector2(fit.center.x, fit.center.y);
  }
}
