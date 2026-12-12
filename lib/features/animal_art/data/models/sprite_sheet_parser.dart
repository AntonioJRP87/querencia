import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art_failure.dart';
import 'package:querencia/features/animal_art/domain/entities/sprite_sheet.dart';

/// Turns the JSON of an exported model (format `1` of the sprite export, spec
/// 006) into a [SpriteSheet]. It only reads the body of each frame, and the
/// depth and the empty frames of the layers of the player (spec 010).
///
/// Anything that is not as the format says is an [AnimalArtFailure] that
/// names the model and the field.
class SpriteSheetParser {
  /// Creates the parser.
  const SpriteSheetParser();

  /// The only format of the JSON that the game understands.
  static const String supportedFormat = '1';

  /// Parses [text], the JSON that was read for [model].
  Either<AnimalArtFailure, SpriteSheet> parse(String model, String text) {
    try {
      return right(_parse(model, text));
    } on _Wrong catch (wrong) {
      return left(AnimalArtFailure(wrong.problem, model, wrong.detail));
    }
  }

  SpriteSheet _parse(String model, String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException catch (error) {
      throw _Wrong(
        AnimalArtProblem.invalidJson,
        'the JSON is not valid: ${error.message}',
      );
    }
    final root = _object(json, 'the JSON');
    final format = root['format'];
    if (format != supportedFormat) {
      throw _Wrong(
        AnimalArtProblem.wrongFormat,
        'the format is $format and the game reads $supportedFormat',
      );
    }
    final canvas = _object(root['canvas'], 'canvas');
    final body = _object(
      _object(root['passes'], 'passes')['body'],
      'passes.body',
    );
    final animations = <String, SpriteAnimation>{};
    for (final item in _list(root['animations'], 'animations')) {
      final animation = _animation(_object(item, 'animations[]'));
      animations[animation.name] = animation;
    }
    return SpriteSheet(
      model: _string(root['model'], 'model'),
      fps: _int(root['fps'], 'fps'),
      canvas: _int(canvas['width'], 'canvas.width'),
      directions: [
        for (final d in _list(root['directions'], 'directions'))
          _string(d, 'directions[]'),
      ],
      atlases: [
        for (final item in _list(body['atlases'], 'passes.body.atlases'))
          _atlas(_object(item, 'passes.body.atlases[]')),
      ],
      animations: animations,
    );
  }

  SpriteAtlasRef _atlas(Map<String, Object?> json) => SpriteAtlasRef(
    name: _string(json['name'], 'atlas.name'),
    file: _string(json['file'], 'atlas.file'),
    width: _int(json['width'], 'atlas.width'),
    height: _int(json['height'], 'atlas.height'),
  );

  SpriteAnimation _animation(Map<String, Object?> json) {
    final name = _string(json['name'], 'animations[].name');
    final directions = _object(json['directions'], '$name.directions');
    return SpriteAnimation(
      name: name,
      loop: json['loop'] == true,
      frames: {
        for (final entry in directions.entries)
          entry.key: [
            for (final frame in _list(entry.value, '$name.${entry.key}'))
              _frame(_object(frame, '$name.${entry.key}[]')),
          ],
      },
    );
  }

  SpriteFrame _frame(Map<String, Object?> json) {
    final name = _string(json['name'], 'frame.name');
    final depthValue = json['depth'];
    final depth = depthValue == null
        ? null
        : _number(depthValue, '$name.depth');
    final body = _object(json['body'], '$name.body');
    if (body['empty'] == true) {
      return SpriteFrame.empty(name: name, depth: depth);
    }
    final rect = _object(body['rect'], '$name.body.rect');
    final offset = _object(body['offset'], '$name.body.offset');
    final pivot = _object(body['pivot_trimmed'], '$name.body.pivot_trimmed');
    return SpriteFrame(
      name: name,
      atlas: _string(body['atlas'], '$name.body.atlas'),
      rect: PixelRect(
        x: _int(rect['x'], '$name.rect.x'),
        y: _int(rect['y'], '$name.rect.y'),
        width: _int(rect['w'], '$name.rect.w'),
        height: _int(rect['h'], '$name.rect.h'),
      ),
      offset: PixelPoint(
        _number(offset['x'], '$name.offset.x'),
        _number(offset['y'], '$name.offset.y'),
      ),
      pivotTrimmed: PixelPoint(
        _number(pivot['x'], '$name.pivot_trimmed.x'),
        _number(pivot['y'], '$name.pivot_trimmed.y'),
      ),
      depth: depth,
    );
  }

  Map<String, Object?> _object(Object? value, String field) {
    if (value is Map<String, Object?>) return value;
    throw _Wrong(AnimalArtProblem.invalidJson, '$field must be an object');
  }

  List<Object?> _list(Object? value, String field) {
    if (value is List<Object?>) return value;
    throw _Wrong(AnimalArtProblem.invalidJson, '$field must be a list');
  }

  String _string(Object? value, String field) {
    if (value is String && value.isNotEmpty) return value;
    throw _Wrong(AnimalArtProblem.invalidJson, '$field must be a text');
  }

  int _int(Object? value, String field) {
    if (value is int) return value;
    throw _Wrong(AnimalArtProblem.invalidJson, '$field must be a whole number');
  }

  double _number(Object? value, String field) {
    if (value is num) return value.toDouble();
    throw _Wrong(AnimalArtProblem.invalidJson, '$field must be a number');
  }
}

class _Wrong implements Exception {
  _Wrong(this.problem, this.detail);

  final AnimalArtProblem problem;
  final String detail;
}
