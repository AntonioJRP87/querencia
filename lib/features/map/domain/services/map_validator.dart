import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/collision_shape.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';
import 'package:querencia/features/map/domain/services/isometric_projection.dart';

/// Checks everything that a map made in Tiled has to follow to be used by the
/// game, and says **all** that is wrong with it, not only the first thing.
///
/// Each problem is a [DesignDataIssue], like the ones of the design data: the
/// file of the map, the part of it (a layer, an object, an attribute) and the
/// reason.
class MapValidator {
  /// Creates the validator.
  const MapValidator({this._resolver = const CollisionResolver()});

  /// Name of the layer of tiles that is the ground.
  static const String groundLayer = 'suelo';

  /// Name of the layer of objects: the things that stand on the map.
  static const String objectsLayer = 'objetos';

  /// Name of the layer of objects that has the blocked zones.
  static const String collisionsLayer = 'colisiones';

  /// Name of the point, in the layer of objects, where the test object starts.
  static const String startPoint = 'inicio';

  /// Name of the layer of objects that has the limits of a staggered map.
  static const String limitsLayer = 'limites';

  /// Name of the rectangle, in the layer of limits, that is the walkable zone.
  static const String walkableZone = 'transitable';

  final CollisionResolver _resolver;

  /// The issues of [document] according to [rules], in this order: layout,
  /// size of the tile, layers, images, objects, blocked zones and start.
  ///
  /// With [requireStart] the map has to say where the test object starts. A
  /// start that it does say is always checked.
  ///
  /// With [requireWalkable] the map has to be staggered and to have, in the
  /// layer of limits, the rectangle that is its walkable zone, at the margin
  /// of the camera or more from every side of the map. A zone that it does
  /// have is always checked.
  List<DesignDataIssue> validate(
    MapDocument document,
    MapRules rules, {
    bool requireStart = false,
    bool requireWalkable = false,
  }) {
    final issues = <DesignDataIssue>[];
    void report(String path, String reason) => issues.add(
      DesignDataIssue(file: document.fileName, path: path, reason: reason),
    );

    final staggered = document.orientation == MapOrientation.staggered;
    if (document.orientation != MapOrientation.isometric && !staggered) {
      report(
        'orientation',
        'must be isometric or staggered but is ${document.orientation.name}',
      );
    } else if (requireWalkable && !staggered) {
      report('orientation', 'must be staggered to have a walkable zone');
    }
    if (staggered) {
      switch (document.staggerAxis) {
        case null:
          report('staggeraxis', 'is required for a staggered map');
        case MapStaggerAxis.columns:
          report('staggeraxis', 'must shift rows (y) but shifts columns (x)');
        case MapStaggerAxis.rows:
      }
    }
    if (document.tileWidth != rules.fileTileWidth) {
      report(
        'tilewidth',
        'must be ${rules.fileTileWidth} but is ${document.tileWidth}',
      );
    }
    if (document.tileHeight != rules.fileTileHeight) {
      report(
        'tileheight',
        'must be ${rules.fileTileHeight} but is ${document.tileHeight}',
      );
    }

    for (final (name, kind) in [
      (groundLayer, MapLayerKind.tiles),
      (objectsLayer, MapLayerKind.objects),
      (collisionsLayer, MapLayerKind.objects),
    ]) {
      final layer = document.layerNamed(name);
      if (layer == null) {
        report('layer "$name"', 'is required');
      } else if (layer.kind != kind) {
        report(
          'layer "$name"',
          'must be ${_describe(kind)} but is ${_describe(layer.kind)}',
        );
      }
    }

    final limits = document.layerNamed(limitsLayer);
    if (limits == null) {
      if (requireWalkable) report('layer "$limitsLayer"', 'is required');
    } else if (limits.kind != MapLayerKind.objects) {
      report(
        'layer "$limitsLayer"',
        'must be ${_describe(MapLayerKind.objects)} but is '
            '${_describe(limits.kind)}',
      );
    }

    for (final image in document.missingImages) {
      report('image "$image"', 'does not exist');
    }

    for (final tileset in document.badAlignments) {
      report(
        'tileset "$tileset"',
        'has an objectalignment that is not supported: use bottom or '
            'bottomleft',
      );
    }

    for (final object in document.objects) {
      if (object.graphicId == null) {
        report('$objectsLayer[${_nameOf(object)}]', 'has no image');
      }
    }

    for (var i = 0; i < document.collisions.length; i++) {
      final points = document.collisions[i].points.length;
      if (points < 3) {
        report(
          '$collisionsLayer[$i]',
          'needs at least 3 points but has $points',
        );
      }
    }

    final rect = document.walkableRect;
    final limitsAreObjects =
        limits != null && limits.kind == MapLayerKind.objects;
    if (rect == null) {
      if (requireWalkable && limitsAreObjects) {
        report('$limitsLayer["$walkableZone"]', 'is required');
      }
    } else {
      final problem = _walkableProblem(document, rules, rect);
      if (problem != null) report('$limitsLayer["$walkableZone"]', problem);
    }

    // A zone with no size is already reported: the start is not judged by it.
    final judged = rect != null && rect.width > 0 && rect.height > 0
        ? document
        : document.copyWith(walkableRect: null);
    final start = document.start;
    if (start == null) {
      if (requireStart) {
        report(
          startPoint,
          'is required: it is where the test object starts',
        );
      }
    } else if (!_isInside(judged, rules, start)) {
      report(
        startPoint,
        staggered && judged.walkableRect != null
            ? 'is outside the walkable zone'
            : 'is outside the map',
      );
    } else if (_resolver.overlaps(
      start,
      rules.testObjectRadius,
      _blockedZones(judged, rules),
    )) {
      report(startPoint, 'is inside a blocked zone');
    }

    return issues;
  }

  /// Size of the drawing of a staggered map, in pixels of the file: the
  /// columns are a tile wide, the rows half a tile high, and the shift of the
  /// rows adds half a tile to the width and half a row to the height.
  ScreenRect _drawing(MapDocument document, MapRules rules) {
    final tileWidth = rules.fileTileWidth;
    final tileHeight = rules.fileTileHeight;
    return ScreenRect(
      left: 0,
      top: 0,
      right: tileWidth * document.widthInTiles + tileWidth / 2,
      bottom: (document.heightInTiles + 1) * tileHeight / 2,
    );
  }

  /// What is wrong with the walkable zone [rect], or null if nothing is.
  String? _walkableProblem(
    MapDocument document,
    MapRules rules,
    ScreenRect rect,
  ) {
    if (rect.width <= 0 || rect.height <= 0) return 'needs a size above 0';

    final drawing = _drawing(document, rules);
    // The camera can go the margin beyond the zone, and the rows of a
    // staggered map are shifted half a tile, so the edge of the drawing is a
    // zigzag: ground is there in every place only from half a tile (wide) or
    // half a row (high) inside it. The zone has to leave room for both, or the
    // camera would show what is not drawn.
    final side =
        rules.cameraMarginTiles * rules.fileTileHeight +
        rules.fileTileWidth / 2;
    final height =
        rules.cameraMarginVerticalTiles * rules.fileTileHeight +
        rules.fileTileHeight / 2;
    final close = <String>[
      for (final (name, distance, needed) in [
        ('left', rect.left - drawing.left, side),
        ('top', rect.top - drawing.top, height),
        ('right', drawing.right - rect.right, side),
        ('bottom', drawing.bottom - rect.bottom, height),
      ])
        if (distance < needed) _tooClose(name, distance, needed),
    ];
    if (close.isEmpty) return null;
    final last = close.removeLast();
    final list = close.isEmpty ? last : '${close.join(', ')} and $last';
    return 'is too close to the edge of the map: $list';
  }

  String _tooClose(String side, double distance, double needed) {
    final actual = _pixels(distance);
    final at = _pixels(needed);
    return '$actual px from the $side (at least $at)';
  }

  /// Whether [point] is inside the map, or inside its walkable zone if it has
  /// one.
  bool _isInside(MapDocument document, MapRules rules, MapPoint point) {
    if (document.orientation != MapOrientation.staggered) {
      return point.x >= 0 &&
          point.y >= 0 &&
          point.x <= document.widthInTiles &&
          point.y <= document.heightInTiles;
    }
    // Back to pixels of the file, with the same projection that read them.
    final inTheFile = IsometricProjection.withOrigin(
      tileWidth: rules.fileTileWidth.toDouble(),
      tileHeight: rules.fileTileHeight.toDouble(),
      originX: 0,
    ).toScreen(point);
    return (document.walkableRect ?? _drawing(document, rules)).contains(
      ScreenPoint(x: inTheFile.x, y: inTheFile.y),
    );
  }

  /// The collisions of the file and, in a map with a walkable zone, the
  /// triangles that keep objects inside it.
  List<CollisionShape> _blockedZones(MapDocument document, MapRules rules) {
    final zone = document.walkableAreaFor(rules);
    return zone == null
        ? document.collisions
        : [...document.collisions, ...zone.blockedTriangles];
  }

  String _pixels(double value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  String _describe(MapLayerKind kind) => switch (kind) {
    MapLayerKind.tiles => 'a layer of tiles',
    MapLayerKind.objects => 'a layer of objects',
    MapLayerKind.other => 'another kind of layer',
  };

  /// The name of the object between quotes, or its number if it has none.
  String _nameOf(MapObject object) =>
      object.name.isEmpty ? '#${object.id}' : '"${object.name}"';
}
