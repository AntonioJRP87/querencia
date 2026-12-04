import 'dart:async';

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:flutter/services.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/features/map/domain/usecases/move_on_map.dart';
import 'package:querencia/game/map/camera_fit.dart';
import 'package:querencia/game/map/components/map_object_component.dart';
import 'package:querencia/game/map/components/test_object_component.dart';
import 'package:querencia/game/map/depth_priority.dart';

/// The game of the map: the ground drawn from the file of Tiled and an image
/// for every object of the map, seen by a camera that shows the whole map.
///
/// The map can be isometric (a rhombus on the screen) or staggered (a
/// rectangle): the ground is drawn by the same component, and what changes is
/// the projection and how the camera fits the drawing.
///
/// It does not read data or the time: it receives a map that is already
/// checked. `flame_tiled` draws the tile layers only, so the objects are
/// components of their own, which is what lets them be ordered by depth.
class MapGame extends FlameGame with DragCallbacks {
  /// Creates the game of [map]. The file and its images are read from the
  /// folder of the maps of the game through [bundle] (the one of the app if it
  /// is null). The test object moves with the given `MoveOnMap`.
  MapGame({
    required this.map,
    AssetBundle? bundle,
    this._moveOnMap = const MoveOnMap(),
  }) : _images = Images(prefix: _mapsFolder, bundle: bundle),
       _bundle = bundle;

  static const String _mapsFolder = 'assets/tiles/';

  /// The map that this game draws.
  final WorldMap map;

  final Images _images;
  final AssetBundle? _bundle;
  final MoveOnMap _moveOnMap;
  late final IsometricProjection _projection;

  /// The ground, drawn by `flame_tiled`.
  late final TiledComponent<FlameGame> ground;

  /// The object that is dragged over the map.
  late final TestObjectComponent testObject;

  final List<MapObjectComponent> _objectComponents = [];

  Future<void>? _moving;
  MapPoint? _pendingTarget;

  /// One component for every object of the map, in the order of the map.
  List<MapObjectComponent> get objectComponents =>
      List.unmodifiable(_objectComponents);

  @override
  Color backgroundColor() => AppColors.paper;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final rules = map.rules;
    ground = await TiledComponent.load(
      map.fileName,
      Vector2(rules.tileWidth.toDouble(), rules.tileHeight.toDouble()),
      bundle: _bundle,
      images: _images,
      priority: groundPriority,
    );
    await world.add(ground);

    final projection = _projection = map.drawing != null
        ? IsometricProjection.forStaggered(rules: rules)
        : IsometricProjection.forMap(
            rules: rules,
            heightInTiles: map.heightInTiles,
          );
    final tiledMap = ground.tileMap.map;
    for (final object in map.objects) {
      final source = tiledMap.tileByGid(object.graphicId ?? 0)?.image?.source;
      if (source == null) continue;
      final image = await _images.load(source);
      final component = MapObjectComponent(
        object: object,
        sprite: Sprite(image),
        // The art is `renderScale` times bigger than the logical size.
        size: Vector2(image.width.toDouble(), image.height.toDouble())
          ..scale(1 / rules.renderScale),
        basePosition: projection.toScreen(object.base),
      );
      _objectComponents.add(component);
      await world.add(component);
    }

    testObject = TestObjectComponent(
      // Without a start point, the object begins in the middle of the map.
      base:
          map.start ??
          MapPoint(x: map.widthInTiles / 2, y: map.heightInTiles / 2),
      rules: rules,
      projection: projection,
      order: map.objects.length,
    );
    await world.add(testObject);

    camera.viewfinder.anchor = Anchor.center;
    _fitCamera(size);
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
    final target = _projection.toMap(
      ScreenPoint(x: inTheWorld.x, y: inTheWorld.y),
    );
    // Not awaited: the use case answers by itself, and the game keeps drawing.
    unawaited(dragTestObjectTo(target));
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) _fitCamera(size);
  }

  void _fitCamera(Vector2 canvas) {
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
