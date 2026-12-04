import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';

/// Reads the rules of the map from `assets/data/map_rules.json`.
///
/// Whatever is wrong with the file comes back as issues of that file, all of
/// them together: a file that is missing or is not JSON, one that is not an
/// object, every value that is missing or is not a positive number, and a
/// margin of the camera that is narrower than half a tile.
class MapRulesSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  MapRulesSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  /// Path of the rules in the app bundle.
  static const String assetPath = 'assets/data/map_rules.json';

  static const String _file = 'map_rules.json';

  final AssetBundle _bundle;

  /// Loads and checks the rules.
  Future<Either<Failure, MapRules>> load() async {
    final String text;
    try {
      text = await _bundle.loadString(assetPath);
    } on Object catch (error) {
      return left(_failure([_issue('', 'cannot be read: $error')]));
    }

    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException catch (error) {
      return left(
        _failure([_issue('', 'is not valid JSON: ${error.message}')]),
      );
    }
    if (json is! Map<String, Object?>) {
      return left(_failure([_issue('', 'must be a JSON object')]));
    }
    final values = json;

    final issues = <DesignDataIssue>[];
    int? positiveInt(String key) {
      if (!values.containsKey(key)) {
        issues.add(_issue(key, 'is required'));
        return null;
      }
      final value = values[key];
      if (value is int && value > 0) return value;
      issues.add(_issue(key, 'must be a positive integer'));
      return null;
    }

    double? positiveNumber(String key) {
      if (!values.containsKey(key)) {
        issues.add(_issue(key, 'is required'));
        return null;
      }
      final value = values[key];
      if (value is num && value > 0) return value.toDouble();
      issues.add(_issue(key, 'must be a positive number'));
      return null;
    }

    final tileWidth = positiveInt('tileWidth');
    final tileHeight = positiveInt('tileHeight');
    final renderScale = positiveInt('renderScale');
    final base = positiveNumber('testObjectBaseTiles');
    final margin = positiveNumber('cameraMarginTiles');
    final verticalMargin = positiveNumber('cameraMarginVerticalTiles');

    // The camera must not reach the notches that the edges of a staggered map
    // have, which are half a tile wide. Only values that are right on their
    // own are compared.
    if (tileWidth != null && tileHeight != null && margin != null) {
      final marginPx = margin * tileHeight;
      if (marginPx < tileWidth / 2) {
        issues.add(
          _issue(
            'cameraMarginTiles',
            'must be at least half the width of the tile '
                '(tileWidth / 2 = ${_pixels(tileWidth / 2)} px, '
                'and it is ${_pixels(marginPx)} px)',
          ),
        );
      }
    }
    if (issues.isNotEmpty) return left(_failure(issues));

    return right(
      MapRules(
        tileWidth: tileWidth!,
        tileHeight: tileHeight!,
        renderScale: renderScale!,
        testObjectBaseTiles: base!,
        cameraMarginTiles: margin!,
        cameraMarginVerticalTiles: verticalMargin!,
      ),
    );
  }

  String _pixels(num value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  DesignDataIssue _issue(String path, String reason) =>
      DesignDataIssue(file: _file, path: path, reason: reason);

  DesignDataFailure _failure(List<DesignDataIssue> issues) =>
      DesignDataFailure(issues);
}
