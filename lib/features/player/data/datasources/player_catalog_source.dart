import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/design_data/data/datasources/rules_file_reader.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';

/// Reads the catalog of the player (`assets/data/player_catalog.json`) and
/// checks it against the index of its art
/// (`assets/player/player_art_index.json`), as RF-3 of spec 010 asks.
///
/// Every problem comes back together, each with its file, field and reason,
/// as a [PlayerCatalogFailure]. A catalog with nothing in it is an
/// [EmptyPlayerCatalogFailure]. The index is only checked when the catalog
/// has no problems of its own, because the layers it must have come from the
/// catalog.
class PlayerCatalogSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  PlayerCatalogSource({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle,
      _reader = RulesFileReader(fileName: _catalogFile, bundle: bundle);

  final AssetBundle _bundle;
  final RulesFileReader _reader;

  static const String _catalogFile = 'player_catalog.json';
  static const String _indexFile = 'player_art_index.json';

  /// Path of the catalog in the app bundle.
  static const String catalogPath = 'assets/data/$_catalogFile';

  /// Path of the index of the art in the app bundle.
  static const String indexPath = 'assets/player/$_indexFile';

  /// How many of each option the GDD fixes (sections 6 and 14).
  static const Map<String, int> _counts = {
    'silhouettes': 2,
    'skinTones': 6,
    'hairstyles': 8,
    'hairColors': 6,
    'outfits': 12,
    'tools': 8,
  };

  static const String _options = 'animations';

  /// Shortest and longest an animation played once can last (RF-3).
  static const double _onceMinSeconds = 0.6;
  static const double _onceMaxSeconds = 1.2;

  /// How far the seconds times the frames per second can be from a whole
  /// number: the seconds are written with 2 decimals (0.67 s are 8.04
  /// frames at 12 fps).
  static const double _frameTolerance = 0.06;

  static final RegExp _colour = RegExp(r'^#[0-9a-fA-F]{6}$');

  /// Loads and checks the catalog.
  Future<Either<Failure, PlayerCatalog>> load() async {
    final read = await _reader.read();
    final fields = read.toNullable();
    if (fields == null) {
      return left(_asCatalogFailure(read.getLeft().toNullable()!));
    }
    if (_isEmpty(fields)) {
      return left(const EmptyPlayerCatalogFailure(_catalogFile));
    }

    final fps = fields.positiveInt('fps');
    final silhouettes = _ids(fields, 'silhouettes');
    final skinTones = _ramps(fields, 'skinTones');
    final hairstyles = _ids(fields, 'hairstyles');
    final hairColors = _ramps(fields, 'hairColors');
    final outfits = _ids(fields, 'outfits');
    final tools = _ids(fields, 'tools');
    final look = _look(
      fields,
      silhouettes: silhouettes,
      skinTones: skinTones,
      hairstyles: hairstyles,
      hairColors: hairColors,
      outfits: outfits,
    );
    final animations = _animations(fields, fps: fps, tools: tools);
    if (fields.hasIssues) return left(PlayerCatalogFailure(fields.issues));

    final catalog = PlayerCatalog(
      fps: fps!,
      silhouettes: silhouettes!,
      skinTones: skinTones!,
      hairstyles: hairstyles!,
      hairColors: hairColors!,
      outfits: outfits!,
      tools: tools!,
      animations: animations!,
      defaultLook: look!,
    );
    final indexIssues = await _checkIndex(catalog);
    if (indexIssues.isNotEmpty) return left(PlayerCatalogFailure(indexIssues));
    return right(catalog);
  }

  PlayerCatalogFailure _asCatalogFailure(Failure failure) =>
      PlayerCatalogFailure(
        failure is DesignDataFailure
            ? failure.issues
            : [
                DesignDataIssue(
                  file: _catalogFile,
                  path: '',
                  reason: failure.message,
                ),
              ],
      );

  /// Whether the catalog has no options at all: none of its lists has
  /// anything in it.
  bool _isEmpty(RulesFields fields) =>
      [
        ..._counts.keys,
        _options,
      ].every((key) {
        final value = fields.peek(key);
        return value == null || (value is List && value.isEmpty);
      });

  /// A list of ids that are texts, not repeated and as many as the GDD says.
  List<String>? _ids(RulesFields fields, String key) {
    final items = fields.list(key);
    if (items == null) return null;
    final ids = <String>[];
    var right = true;
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item is! String || item.trim().isEmpty) {
        fields.issue('$key[$i]', 'must be a text that is not empty');
        right = false;
      } else if (ids.contains(item)) {
        fields.issue('$key[$i]', 'repeats the id $item');
        right = false;
      } else {
        ids.add(item);
      }
    }
    right = _checkCount(fields, key, items.length) && right;
    return right ? ids : null;
  }

  /// A list of ramps: each one an id and from 3 to 5 colours.
  List<ColorRamp>? _ramps(RulesFields fields, String key) {
    final items = fields.objects(key);
    if (items == null) return null;
    final count = (fields.peek(key)! as List).length;
    var right = items.length == count;
    final ramps = <ColorRamp>[];
    final ids = <String>{};
    for (final item in items) {
      final id = item.nonEmptyString('id');
      final repeated = id != null && !ids.add(id);
      if (repeated) item.issue('id', 'repeats the id $id');
      final colours = _colours(item);
      if (id == null || repeated || colours == null) {
        right = false;
      } else {
        ramps.add(ColorRamp(id: id, colors: colours));
      }
    }
    right = _checkCount(fields, key, count) && right;
    return right ? ramps : null;
  }

  List<Rgb>? _colours(RulesFields item) {
    final values = item.list('ramp');
    if (values == null) return null;
    if (values.length < 3 || values.length > 5) {
      item.issue(
        'ramp',
        'must have from 3 to 5 colours but has ${values.length}',
      );
      return null;
    }
    final colours = <Rgb>[];
    for (var i = 0; i < values.length; i++) {
      final value = values[i];
      if (value is! String || !_colour.hasMatch(value)) {
        item.issue('ramp[$i]', 'must be a colour #RRGGBB');
        continue;
      }
      final hex = int.parse(value.substring(1), radix: 16);
      colours.add(Rgb((hex >> 16) & 0xff, (hex >> 8) & 0xff, hex & 0xff));
    }
    return colours.length == values.length ? colours : null;
  }

  bool _checkCount(RulesFields fields, String key, int count) {
    final expected = _counts[key]!;
    if (count == expected) return true;
    fields.issue(key, 'must have $expected items but has $count');
    return false;
  }

  /// The look by default, whose every part must be in the catalog.
  PlayerLook? _look(
    RulesFields fields, {
    required List<String>? silhouettes,
    required List<ColorRamp>? skinTones,
    required List<String>? hairstyles,
    required List<ColorRamp>? hairColors,
    required List<String>? outfits,
  }) {
    final look = fields.nested('defaultLook');
    if (look == null) return null;

    String? part(String key, List<String>? ids, String what) {
      final id = look.nonEmptyString(key);
      if (id == null || ids == null) return null;
      if (ids.contains(id)) return id;
      look.issue(key, 'is not $what of the catalog');
      return null;
    }

    final silhouette = part('silhouette', silhouettes, 'a silhouette');
    final skinTone = part(
      'skinTone',
      skinTones?.map((r) => r.id).toList(),
      'a skin tone',
    );
    final hairstyle = part('hairstyle', hairstyles, 'a hairstyle');
    final hairColor = part(
      'hairColor',
      hairColors?.map((r) => r.id).toList(),
      'a hair colour',
    );
    final outfit = part('outfit', outfits, 'an outfit');
    if (silhouette == null ||
        skinTone == null ||
        hairstyle == null ||
        hairColor == null ||
        outfit == null) {
      return null;
    }
    return PlayerLook(
      silhouette: silhouette,
      skinTone: skinTone,
      hairstyle: hairstyle,
      hairColor: hairColor,
      outfit: outfit,
    );
  }

  /// The 18 animations, each once, with right seconds, loop and tools.
  List<PlayerAnimationSpec>? _animations(
    RulesFields fields, {
    required int? fps,
    required List<String>? tools,
  }) {
    final items = fields.objects(_options);
    if (items == null) return null;
    final specs = <PlayerAnimation, PlayerAnimationSpec>{};
    var right = (fields.peek(_options)! as List).length == items.length;
    for (final item in items) {
      final spec = _animation(item, fps: fps, tools: tools);
      if (spec == null) {
        right = false;
      } else if (specs.containsKey(spec.animation)) {
        item.issue('id', 'repeats the id ${spec.animation.wire}');
        right = false;
      } else {
        specs[spec.animation] = spec;
      }
    }
    // Lacking means that no item is called so, whatever else is wrong with
    // the items: a wrong duration does not also make its animation lacking.
    final named = {
      for (final item in fields.peek(_options)! as List)
        if (item is Map) item['id'],
    };
    for (final animation in PlayerAnimation.values) {
      if (!named.contains(animation.wire)) {
        fields.issue(_options, 'lacks ${animation.wire}');
        right = false;
      }
    }
    if (!right) return null;
    return [for (final a in PlayerAnimation.values) specs[a]!];
  }

  PlayerAnimationSpec? _animation(
    RulesFields item, {
    required int? fps,
    required List<String>? tools,
  }) {
    final id = item.nonEmptyString('id');
    final animation = id == null ? null : PlayerAnimation.fromWire(id);
    if (id != null && animation == null) {
      item.issue('id', 'is not an animation of the player');
    }
    final seconds = item.positiveNumber('seconds');
    final loop = item.boolean('loop');
    var right = animation != null && seconds != null && loop != null;

    if (seconds != null && loop == false) {
      if (seconds < _onceMinSeconds || seconds > _onceMaxSeconds) {
        item.issue(
          'seconds',
          'must be from $_onceMinSeconds to $_onceMaxSeconds s '
              'for an animation played once',
        );
        right = false;
      }
    }
    if (seconds != null && fps != null) {
      final frames = seconds * fps;
      if ((frames - frames.round()).abs() > _frameTolerance) {
        item.issue('seconds', 'must be a whole number of frames at $fps fps');
        right = false;
      }
    }

    final names = item.list('tools');
    final used = <String>[];
    if (names == null) {
      right = false;
    } else {
      for (var i = 0; i < names.length; i++) {
        final name = names[i];
        if (name is! String || (tools != null && !tools.contains(name))) {
          item.issue('tools[$i]', 'is not a tool of the catalog');
          right = false;
        } else {
          used.add(name);
        }
      }
    }
    if (!right) return null;
    return PlayerAnimationSpec(
      animation: animation!,
      seconds: seconds!,
      loop: loop!,
      tools: used,
    );
  }

  /// The issues of the index of the art against [catalog]: every layer that
  /// the catalog needs, with every animation it uses in the 8 directions and
  /// the frames of its duration.
  Future<List<DesignDataIssue>> _checkIndex(PlayerCatalog catalog) async {
    final issues = <DesignDataIssue>[];
    void issue(String path, String reason) => issues.add(
      DesignDataIssue(file: _indexFile, path: path, reason: reason),
    );

    final Object? json;
    try {
      json = jsonDecode(await _bundle.loadString(indexPath));
    } on FormatException catch (error) {
      issue('', 'is not valid JSON: ${error.message}');
      return issues;
    } on Object catch (error) {
      issue('', 'cannot be read: $error');
      return issues;
    }
    if (json is! Map<String, Object?>) {
      issue('', 'must be a JSON object');
      return issues;
    }

    if (!json.containsKey('fps')) {
      issue('fps', 'is required');
    } else if (json['fps'] != catalog.fps) {
      issue('fps', 'must be ${catalog.fps}, as in the catalog');
    }
    final models = json['models'];
    if (models is! Map<String, Object?>) {
      issue('models', models == null ? 'is required' : 'must be an object');
      return issues;
    }

    for (final (layer, animations) in _layersOf(catalog)) {
      final path = 'models.${layer.modelId}';
      final clips = models[layer.modelId];
      if (clips is! Map<String, Object?>) {
        issue(path, clips == null ? 'is required' : 'must be an object');
        continue;
      }
      for (final spec in animations) {
        final clipPath = '$path.${spec.animation.wire}';
        final directions = clips[spec.animation.wire];
        if (directions is! Map<String, Object?>) {
          issue(
            clipPath,
            directions == null ? 'is required' : 'must be an object',
          );
          continue;
        }
        final expected = spec.frames(catalog.fps);
        for (final facing in AnimalFacing.values) {
          final frames = directions[facing.name];
          if (frames == null) {
            issue('$clipPath.${facing.name}', 'is required');
          } else if (frames is! int || frames <= 0) {
            issue('$clipPath.${facing.name}', 'must be a whole number above 0');
          } else if (frames != expected) {
            issue(
              '$clipPath.${facing.name}',
              'has $frames frames but the catalog says $expected',
            );
          }
        }
      }
    }
    return issues;
  }

  /// Every layer of [catalog] with the animations it has: the body, the
  /// features, the outfits and the hairstyles of each silhouette have all of
  /// them; each tool, only the ones that use it.
  static Iterable<(PlayerLayer, List<PlayerAnimationSpec>)> _layersOf(
    PlayerCatalog catalog,
  ) sync* {
    final all = catalog.animations;
    for (final silhouette in catalog.silhouettes) {
      yield (PlayerLayer.body(silhouette), all);
      yield (PlayerLayer.features(silhouette), all);
      for (final outfit in catalog.outfits) {
        yield (PlayerLayer.outfit(outfit, silhouette), all);
      }
      for (final hairstyle in catalog.hairstyles) {
        yield (PlayerLayer.hair(hairstyle, silhouette), all);
      }
    }
    for (final tool in catalog.tools) {
      yield (
        PlayerLayer.tool(tool),
        [
          for (final spec in all)
            if (spec.tools.contains(tool)) spec,
        ],
      );
    }
  }
}
