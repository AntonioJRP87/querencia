import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:flutter/services.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/features/map/domain/entities/world_map.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/game/map/camera_fit.dart';
import 'package:querencia/game/map/components/map_object_component.dart';
import 'package:querencia/game/map/depth_priority.dart';

/// The game of the isometric map: the ground drawn from the file of Tiled and
/// an image for every object of the map, seen by a camera that shows the whole
/// map.
///
/// It does not read data or the time: it receives a map that is already
/// checked. `flame_tiled` draws the tile layers only, so the objects are
/// components of their own, which is what lets them be ordered by depth.
class MapGame extends FlameGame {
  /// Creates the game of [map]. The file and its images are read from the
  /// folder of the maps of the game through [bundle] (the one of the app if it
  /// is null).
  MapGame({required this.map, AssetBundle? bundle})
    : _images = Images(prefix: _mapsFolder, bundle: bundle),
      _bundle = bundle;

  static const String _mapsFolder = 'assets/tiles/';

  /// The map that this game draws.
  final WorldMap map;

  final Images _images;
  final AssetBundle? _bundle;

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

    final projection = IsometricProjection.forMap(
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

    camera.viewfinder.anchor = Anchor.center;
    _fitCamera(size);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) _fitCamera(size);
  }

  void _fitCamera(Vector2 canvas) {
    final rules = map.rules;
    final fit = fitMap(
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
