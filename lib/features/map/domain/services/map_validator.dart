import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_object.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/services/collision_resolver.dart';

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

  final CollisionResolver _resolver;

  /// The issues of [document] according to [rules], in this order: layout,
  /// size of the tile, layers, images, objects, blocked zones and start.
  ///
  /// With [requireStart] the map has to say where the test object starts. A
  /// start that it does say is always checked.
  List<DesignDataIssue> validate(
    MapDocument document,
    MapRules rules, {
    bool requireStart = false,
  }) {
    final issues = <DesignDataIssue>[];
    void report(String path, String reason) => issues.add(
      DesignDataIssue(file: document.fileName, path: path, reason: reason),
    );

    if (document.orientation != MapOrientation.isometric) {
      report(
        'orientation',
        'must be isometric but is ${document.orientation.name}',
      );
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

    for (final image in document.missingImages) {
      report('image "$image"', 'does not exist');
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

    final start = document.start;
    if (start == null) {
      if (requireStart) {
        report(
          startPoint,
          'is required: it is where the test object starts',
        );
      }
    } else if (start.x < 0 ||
        start.y < 0 ||
        start.x > document.widthInTiles ||
        start.y > document.heightInTiles) {
      report(startPoint, 'is outside the map');
    } else if (_resolver.overlaps(
      start,
      rules.testObjectRadius,
      document.collisions,
    )) {
      report(startPoint, 'is inside a blocked zone');
    }

    return issues;
  }

  String _describe(MapLayerKind kind) => switch (kind) {
    MapLayerKind.tiles => 'a layer of tiles',
    MapLayerKind.objects => 'a layer of objects',
    MapLayerKind.other => 'another kind of layer',
  };

  /// The name of the object between quotes, or its number if it has none.
  String _nameOf(MapObject object) =>
      object.name.isEmpty ? '#${object.id}' : '"${object.name}"';
}
