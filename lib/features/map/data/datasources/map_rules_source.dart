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
/// object, and every value that is missing or is not a positive number.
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
    if (issues.isNotEmpty) return left(_failure(issues));

    return right(
      MapRules(
        tileWidth: tileWidth!,
        tileHeight: tileHeight!,
        renderScale: renderScale!,
        testObjectBaseTiles: base!,
      ),
    );
  }

  DesignDataIssue _issue(String path, String reason) =>
      DesignDataIssue(file: _file, path: path, reason: reason);

  DesignDataFailure _failure(List<DesignDataIssue> issues) =>
      DesignDataFailure(issues);
}
