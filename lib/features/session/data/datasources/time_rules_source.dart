import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/guard.dart';
import 'package:querencia/core/time/time_rules.dart';

/// Reads the time rules of the game from `assets/data/time_rules.json`.
class TimeRulesSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  TimeRulesSource({required this._logger, AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  /// Path of the time rules file in the app bundle.
  static const String assetPath = 'assets/data/time_rules.json';

  final AppLogger _logger;
  final AssetBundle _bundle;

  /// Loads and checks the rules.
  ///
  /// Returns a failure, and logs it, if the file is missing, is not a JSON
  /// object or has a value that is missing or not a positive integer.
  Future<Either<Failure, TimeRules>> load() => guard(() async {
    final json = jsonDecode(await _bundle.loadString(assetPath));
    if (json is! Map<String, Object?>) {
      throw const FormatException('time_rules.json must be a JSON object');
    }
    return TimeRules.fromJson(json);
  }, logger: _logger);
}
