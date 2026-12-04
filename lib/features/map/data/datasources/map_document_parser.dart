import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';
import 'package:querencia/features/map/domain/services/map_validator.dart';
import 'package:tiled/tiled.dart' as tiled;

/// Reads the text of a map made in Tiled and says what it contains, without
/// judging it: the validator does that.
///
/// It does not touch the disk or the bundle of the app. It is given the text
/// and a way to ask whether an image exists, so the same reader serves the
/// game and the check of the continuous integration, which reads the files
/// from the disk.
///
/// Tiled gives the positions of an isometric map in pixels of the file,
/// measured in units of the **height** of the tile; here they are divided by
/// it to have tiles. In a staggered map they are plain pixels of the screen,
/// and the same projection that draws the map turns them into tiles (with the
/// origin at the corner of the drawing). A tile object of a staggered map is
/// placed by the alignment of its tileset: at the bottom, which is what an
/// unspecified one means as in an isometric map, or at the bottom left. Any
/// other alignment is reported in `badAlignments`. Tilesets have to be
/// embedded in the map: one that lives in its own file is reported. A shape
/// that is not a rectangle or a polygon (an ellipse, an open line) is read as
/// a shape with no points, which the
/// validator reports, and the rotation of the shapes is not taken into
/// account.
class MapDocumentParser {
  /// Creates the reader.
  const MapDocumentParser();

  /// The highest bits of the number of a tile say whether it is flipped.
  static const int _flipFlags = 0xF0000000;

  /// Reads [contents], the text of the map called [fileName].
  ///
  /// [imageExists] is asked, with the path as it is written in the map, for
  /// each image that the map uses. The result is a [DesignDataFailure] with an
  /// issue of the file when the text cannot be read as a map or when it uses a
  /// tileset that is outside of it.
  Either<Failure, MapDocument> parse({
    required String fileName,
    required String contents,
    required bool Function(String imagePath) imageExists,
  }) {
    final tiled.TiledMap map;
    try {
      map = tiled.TileMapParser.parseTmx(contents);
    } on Object catch (error) {
      return left(
        DesignDataFailure([
          DesignDataIssue(
            file: fileName,
            path: '',
            reason: 'is not valid TMX: ${_describe(error)}',
          ),
        ]),
      );
    }

    final external = [
      for (final tileset in map.tilesets)
        if (tileset.source != null) tileset.source!,
    ];
    if (external.isNotEmpty) {
      return left(
        DesignDataFailure([
          for (final source in external)
            DesignDataIssue(
              file: fileName,
              path: 'tileset "$source"',
              reason: 'is in its own file: embed the tileset in the map',
            ),
        ]),
      );
    }

    final staggered = map.orientation == tiled.MapOrientation.staggered;
    // Tiled measures the positions of an isometric map in units of the height
    // of the tile; those of a staggered map are pixels of the screen.
    final unit = map.tileHeight.toDouble();
    final projection = IsometricProjection.withOrigin(
      tileWidth: map.tileWidth.toDouble(),
      tileHeight: unit,
      originX: 0,
    );
    MapPoint toTiles(double x, double y) => staggered
        ? projection.toMap(ScreenPoint(x: x, y: y))
        : MapPoint(x: x / unit, y: y / unit);

    final collisionsLayer = _objectGroup(map, MapValidator.collisionsLayer);
    final collisionObjects = collisionsLayer?.objects ?? const [];
    final collisions = [
      for (final object in collisionObjects)
        CollisionShape(points: _shape(object, toTiles)),
    ];
    // Where each shape starts, in tiles: the base of the object it belongs to.
    final origins = [
      for (final object in collisionObjects) toTiles(object.x, object.y),
    ];

    final objects = <MapObject>[];
    final badAlignments = <String>[];
    MapPoint? start;
    final objectsLayer = _objectGroup(map, MapValidator.objectsLayer);
    if (objectsLayer != null) {
      for (final object in objectsLayer.objects) {
        if (object.isPoint && object.name == MapValidator.startPoint) {
          start = toTiles(object.x, object.y);
          continue;
        }
        final gid = object.gid;
        var baseX = object.x;
        if (staggered && gid != null) {
          final alignment = _alignmentOf(map, gid);
          final unplaceable = alignment.name;
          if (unplaceable != null) {
            if (!badAlignments.contains(unplaceable)) {
              badAlignments.add(unplaceable);
            }
          } else if (alignment.leftAligned) {
            baseX += object.width / 2;
          }
        }
        final base = toTiles(baseX, object.y);
        objects.add(
          MapObject(
            id: object.id,
            name: object.name,
            base: base,
            order: objects.length,
            graphicId: gid == null ? null : gid & ~_flipFlags,
            footprint: _footprintOf(
              name: object.name,
              base: base,
              names: [for (final c in collisionObjects) c.name],
              origins: origins,
              shapes: collisions,
            ),
          ),
        );
      }
    }

    return right(
      MapDocument(
        fileName: fileName,
        orientation: _orientation(map.orientation),
        tileWidth: map.tileWidth,
        tileHeight: map.tileHeight,
        widthInTiles: map.width,
        heightInTiles: map.height,
        layers: [
          for (final layer in map.layers)
            MapLayerInfo(name: layer.name, kind: _kind(layer.type)),
        ],
        objects: objects,
        collisions: collisions,
        missingImages: _missingImages(map, imageExists),
        start: start,
        staggerAxis: _staggerAxis(map.staggerAxis),
        walkableRect: _walkableRect(map),
        badAlignments: badAlignments,
      ),
    );
  }

  /// The shape of the layer of collisions that has the [name] of an object and
  /// starts at its [base] (to a tenth of a millimetre of a tile), or null. A
  /// shape with no name is never the footprint of an object.
  CollisionShape? _footprintOf({
    required String name,
    required MapPoint base,
    required List<String> names,
    required List<MapPoint> origins,
    required List<CollisionShape> shapes,
  }) {
    if (name.isEmpty) return null;
    for (var i = 0; i < shapes.length; i++) {
      if (names[i] != name) continue;
      if ((origins[i].x - base.x).abs() < 1e-4 &&
          (origins[i].y - base.y).abs() < 1e-4) {
        return shapes[i];
      }
    }
    return null;
  }

  /// The first layer of objects called [name], or null.
  tiled.ObjectGroup? _objectGroup(tiled.TiledMap map, String name) {
    for (final layer in map.layers) {
      if (layer is tiled.ObjectGroup && layer.name == name) return layer;
    }
    return null;
  }

  /// How the tile object with the number [gid] is aligned, by its tileset.
  ///
  /// `name` is the name of the tileset when the alignment cannot be placed,
  /// and `leftAligned` says that the position is the bottom left corner of
  /// the image and not the middle of its bottom.
  ({String? name, bool leftAligned}) _alignmentOf(
    tiled.TiledMap map,
    int gid,
  ) {
    final tiled.Tileset tileset;
    try {
      tileset = map.tilesetByTileGId(gid & ~_flipFlags);
    } on Object {
      return (name: null, leftAligned: false);
    }
    return switch (tileset.objectAlignment) {
      tiled.ObjectAlignment.unspecified ||
      tiled.ObjectAlignment.bottom => (name: null, leftAligned: false),
      tiled.ObjectAlignment.bottomLeft => (name: null, leftAligned: true),
      _ => (name: tileset.name ?? '', leftAligned: false),
    };
  }

  /// The rectangle called `transitable` of the layer of limits, in pixels of
  /// the file, or null if there is no such layer or rectangle.
  ScreenRect? _walkableRect(tiled.TiledMap map) {
    final group = _objectGroup(map, MapValidator.limitsLayer);
    if (group == null) return null;
    for (final object in group.objects) {
      if (object.name == MapValidator.walkableZone && object.isRectangle) {
        return ScreenRect(
          left: object.x,
          top: object.y,
          right: object.x + object.width,
          bottom: object.y + object.height,
        );
      }
    }
    return null;
  }

  MapStaggerAxis? _staggerAxis(tiled.StaggerAxis? axis) => switch (axis) {
    tiled.StaggerAxis.y => MapStaggerAxis.rows,
    tiled.StaggerAxis.x => MapStaggerAxis.columns,
    null => null,
  };

  /// The corners of a rectangle or a polygon, in tiles; nothing for any other
  /// shape.
  List<MapPoint> _shape(
    tiled.TiledObject object,
    MapPoint Function(double x, double y) toTiles,
  ) {
    if (object.isPolygon) {
      return [
        for (final p in object.polygon) toTiles(object.x + p.x, object.y + p.y),
      ];
    }
    if (object.isRectangle) {
      final right = object.x + object.width;
      final bottom = object.y + object.height;
      return [
        toTiles(object.x, object.y),
        toTiles(right, object.y),
        toTiles(right, bottom),
        toTiles(object.x, bottom),
      ];
    }
    return const [];
  }

  /// Every image of the tilesets that [imageExists] says does not exist, once
  /// each and in the order they appear.
  List<String> _missingImages(
    tiled.TiledMap map,
    bool Function(String) imageExists,
  ) {
    final asked = <String>{};
    final missing = <String>[];
    void check(tiled.TiledImage? image) {
      final source = image?.source;
      if (source == null || !asked.add(source)) return;
      if (!imageExists(source)) missing.add(source);
    }

    for (final tileset in map.tilesets) {
      check(tileset.image);
      for (final tile in tileset.tiles) {
        check(tile.image);
      }
    }
    return missing;
  }

  MapOrientation _orientation(tiled.MapOrientation? orientation) =>
      switch (orientation) {
        tiled.MapOrientation.isometric => MapOrientation.isometric,
        tiled.MapOrientation.staggered => MapOrientation.staggered,
        tiled.MapOrientation.orthogonal => MapOrientation.orthogonal,
        _ => MapOrientation.other,
      };

  MapLayerKind _kind(tiled.LayerType type) => switch (type) {
    tiled.LayerType.tileLayer => MapLayerKind.tiles,
    tiled.LayerType.objectGroup => MapLayerKind.objects,
    _ => MapLayerKind.other,
  };

  String _describe(Object error) => switch (error) {
    final tiled.ParsingException e => '${e.name}: ${e.reason}',
    _ => '$error',
  };
}
