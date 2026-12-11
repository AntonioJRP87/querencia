import 'dart:math';

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';
import 'package:querencia/game/map/components/map_object_component.dart';
import 'package:querencia/game/map/depth_priority.dart';
import 'package:querencia/game/world_time/measure_light.dart';
import 'package:querencia/game/world_time/world_time_controller.dart';
import 'package:querencia/game/world_time/world_time_debug_target.dart';
import 'package:querencia/game/world_time/world_time_inputs.dart';
import 'package:querencia/game/world_time/world_time_layers.dart';

/// What the games of a map have in common: the ground drawn from the file of
/// Tiled and an image for every object of the map, with the projection that
/// puts a point of the map on the screen.
///
/// The map can be isometric (a rhombus on the screen) or staggered (a
/// rectangle): the ground is drawn by the same component, and what changes is
/// the projection. What the game does with the map, and how its camera looks at
/// it, is up to each game: [placeCamera] says where the camera is, and
/// [onSceneLoaded] is where a game adds what is its own.
///
/// With [WorldTimeInputs], it also shows the seasons, the light and the
/// weather (spec 009): a [WorldTimeController] and its layers, under the
/// interface. Without them the map is drawn as it is.
///
/// It does not read data or the time: it receives a map that is already
/// checked. `flame_tiled` draws the tile layers only, so the objects are
/// components of their own, which is what lets them be ordered by depth.
abstract class MapSceneGame extends FlameGame implements WorldTimeDebugTarget {
  /// Creates the game of [map]. The file and its images are read from the
  /// folder of the maps of the game through [bundle] (the one of the app if it
  /// is null).
  MapSceneGame({
    required this.map,
    AssetBundle? bundle,
    WorldTimeInputs? worldTime,
  }) : _images = Images(prefix: _mapsFolder, bundle: bundle),
       _bundle = bundle,
       _worldTimeInputs = worldTime;

  static const String _mapsFolder = 'assets/tiles/';

  /// The map that this game draws.
  final WorldMap map;

  final Images _images;
  final AssetBundle? _bundle;
  final WorldTimeInputs? _worldTimeInputs;
  WorldTimeController? _worldTime;
  WorldOverrides? _pendingOverrides;
  Hemisphere? _pendingHemisphere;
  MeasureLight? _measureLight;

  /// What is seen of the seasons, the light and the weather; `null` if the
  /// game was made without world time or is not loaded yet.
  WorldTimeController? get worldTime => _worldTime;

  /// Puts a point of the map on the screen, and the other way round.
  late final IsometricProjection projection;

  /// The ground, drawn by `flame_tiled`.
  late final TiledComponent<FlameGame> ground;

  final List<MapObjectComponent> _objectComponents = [];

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

    projection = map.drawing != null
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

    await onSceneLoaded();
    await _addWorldTime();

    camera.viewfinder.anchor = Anchor.center;
    placeCamera(size);
  }

  /// Called when the ground and the objects are in the world, so that a game
  /// can add what is its own.
  Future<void> onSceneLoaded() async {}

  /// Puts the camera where it has to be for a canvas of [canvas] logical
  /// pixels. It is called when the scene is loaded and every time the canvas
  /// changes.
  void placeCamera(Vector2 canvas);

  Future<void> _addWorldTime() async {
    final inputs = _worldTimeInputs;
    if (inputs == null) return;
    final controller = WorldTimeController(
      setup: inputs.setup,
      clock: inputs.clock,
      getDisplayedWeatherDays: inputs.getDisplayedWeatherDays,
      logger: inputs.logger,
      random: inputs.random,
    );
    // What the dev tools asked before the map was loaded.
    final overrides = _pendingOverrides;
    if (overrides != null) controller.setOverrides(overrides);
    final hemisphere = _pendingHemisphere;
    if (hemisphere != null) controller.setHemisphere(hemisphere);
    controller.setMeasureLight(_measureLight);
    _worldTime = controller;
    await add(controller);
    await camera.viewport.addAll(
      worldTimeLayers(controller, inputs.random ?? Random()),
    );
  }

  /// Forces a weather or a season for what is seen (dev, RF-47). Before the
  /// map is loaded it is kept and applied when it loads.
  @override
  void setWorldOverrides(WorldOverrides overrides) {
    _pendingOverrides = overrides;
    _worldTime?.setOverrides(overrides);
  }

  /// Changes the hemisphere used for what is seen (RF-8). Before the map is
  /// loaded it is kept and applied when it loads.
  @override
  void setHemisphere(Hemisphere hemisphere) {
    _pendingHemisphere = hemisphere;
    _worldTime?.setHemisphere(hemisphere);
  }

  /// The light of the measure in use, if any (dev, RNF-1).
  MeasureLight? get measureLight => _measureLight;

  /// Puts the light of the measure of performance, or takes it away with
  /// `null` (dev, RNF-1, D-9). Before the map is loaded it is kept and
  /// applied when it loads.
  void setMeasureLight(MeasureLight? light) {
    _measureLight = light;
    _worldTime?.setMeasureLight(light);
  }

  /// In the background the world stops; when the game comes back it fades
  /// to the hour seen (RF-38).
  @override
  void lifecycleStateChange(AppLifecycleState state) {
    super.lifecycleStateChange(state);
    if (state == AppLifecycleState.resumed) {
      _worldTime?.resume();
    } else {
      _worldTime?.pause();
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) placeCamera(size);
  }
}
