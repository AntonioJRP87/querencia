import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';

/// Reads a file of rules from `assets/data/` and checks its fields, one by
/// one, collecting every problem instead of stopping at the first.
///
/// A file that is missing, is not JSON or is not an object comes back as a
/// single issue of that file. For the rest, the reader gives a [RulesFields]
/// to read each value from, which records an issue for every value that is
/// missing or wrong.
class RulesFileReader {
  /// Creates a reader of [fileName] (for example `controls_rules.json`) in
  /// [bundle], or in the app bundle.
  RulesFileReader({required this.fileName, AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  /// Name of the file, without folder.
  final String fileName;

  final AssetBundle _bundle;

  /// Path of the file in the app bundle.
  String get assetPath => 'assets/data/$fileName';

  /// Reads the file.
  Future<Either<Failure, RulesFields>> read() async {
    final String text;
    try {
      text = await _bundle.loadString(assetPath);
    } on Object catch (error) {
      return left(_failure('cannot be read: $error'));
    }

    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException catch (error) {
      return left(_failure('is not valid JSON: ${error.message}'));
    }
    if (json is! Map<String, Object?>) {
      return left(_failure('must be a JSON object'));
    }
    return right(RulesFields._(fileName, json));
  }

  DesignDataFailure _failure(String reason) => DesignDataFailure([
    DesignDataIssue(file: fileName, path: '', reason: reason),
  ]);
}

/// The values of a file of rules, read with the checks that each kind of
/// value needs. Every wrong value adds an issue to [issues] and gives `null`.
class RulesFields {
  RulesFields._(this._file, this._values) : _prefix = '', issues = [];

  RulesFields._inside(
    this._file,
    this._values,
    this._prefix,
    this.issues,
  );

  final String _file;
  final Map<String, Object?> _values;
  final String _prefix;

  /// The problems found so far, in the order they were found. The fields of
  /// an object inside this one (see [nested] and [objects]) add to this list.
  final List<DesignDataIssue> issues;

  /// Whether any value was missing or wrong.
  bool get hasIssues => issues.isNotEmpty;

  /// The failure with all the issues.
  DesignDataFailure get failure => DesignDataFailure(List.of(issues));

  /// A whole number above 0.
  int? positiveInt(String key) {
    if (!_has(key)) return null;
    final value = _values[key];
    if (value is int && value > 0) return value;
    issue(key, 'must be a positive integer');
    return null;
  }

  /// A number above 0.
  double? positiveNumber(String key) {
    if (!_has(key)) return null;
    final value = _values[key];
    if (value is num && value > 0) return value.toDouble();
    issue(key, 'must be a positive number');
    return null;
  }

  /// A number above 0 and up to 1.
  double? aboveZeroUpToOne(String key) {
    if (!_has(key)) return null;
    final value = _values[key];
    if (value is num && value > 0 && value <= 1) return value.toDouble();
    issue(key, 'must be a number above 0 and up to 1');
    return null;
  }

  /// A number from 0 to 1, both included.
  double? fromZeroToOne(String key) {
    if (!_has(key)) return null;
    final value = _values[key];
    if (value is num && value >= 0 && value <= 1) return value.toDouble();
    issue(key, 'must be a number from 0 to 1');
    return null;
  }

  /// A number from [min] to [max], both included.
  double? numberFromTo(String key, {required double min, required double max}) {
    if (!_has(key)) return null;
    final value = _values[key];
    if (value is num && value >= min && value <= max) return value.toDouble();
    issue(key, 'must be a number from ${_plain(min)} to ${_plain(max)}');
    return null;
  }

  /// A number of 0 or more.
  double? nonNegativeNumber(String key) {
    if (!_has(key)) return null;
    final value = _values[key];
    if (value is num && value >= 0) return value.toDouble();
    issue(key, 'must be a number of 0 or more');
    return null;
  }

  /// A whole number of 0 or more.
  int? nonNegativeInt(String key) {
    if (!_has(key)) return null;
    final value = _values[key];
    if (value is int && value >= 0) return value;
    issue(key, 'must be a whole number of 0 or more');
    return null;
  }

  /// A JSON object, as it is, for the caller to check its fields; `null` (with
  /// an issue) if the field is missing or is not an object.
  Map<String, Object?>? object(String key) {
    if (!_has(key)) return null;
    final value = _values[key];
    if (value is Map<String, Object?>) return value;
    issue(key, 'must be an object');
    return null;
  }

  /// A JSON list, as it is, for the caller to check its items; `null` (with an
  /// issue) if the field is missing or is not a list.
  List<Object?>? list(String key) {
    if (!_has(key)) return null;
    final value = _values[key];
    if (value is List<Object?>) return value;
    issue(key, 'must be a list');
    return null;
  }

  /// A text that is not empty.
  String? nonEmptyString(String key) {
    if (!_has(key)) return null;
    final value = _values[key];
    if (value is String && value.trim().isNotEmpty) return value;
    issue(key, 'must be a text that is not empty');
    return null;
  }

  /// The fields of the object [key], whose issues are written as
  /// `key.field` in [issues]; `null` (with an issue) if it is missing or is
  /// not an object.
  RulesFields? nested(String key) {
    final map = object(key);
    if (map == null) return null;
    return RulesFields._inside(_file, map, '$_prefix$key.', issues);
  }

  /// The fields of each object of the list [key], whose issues are written as
  /// `key[0].field`; an item that is not an object gives an issue and is left
  /// out. `null` (with an issue) if the list is missing or is not a list.
  List<RulesFields>? objects(String key) {
    final items = list(key);
    if (items == null) return null;
    final result = <RulesFields>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item is Map<String, Object?>) {
        result.add(
          RulesFields._inside(_file, item, '$_prefix$key[$i].', issues),
        );
      } else {
        issue('$key[$i]', 'must be an object');
      }
    }
    return result;
  }

  /// `true` or `false`.
  bool? boolean(String key) {
    if (!_has(key)) return null;
    final value = _values[key];
    if (value is bool) return value;
    issue(key, 'must be true or false');
    return null;
  }

  /// The value of [key] as it is, or `null` if there is none, without
  /// recording any issue: to look at a value before reading it.
  Object? peek(String key) => _values[key];

  /// The names of the fields that the object has.
  Iterable<String> get keys => _values.keys;

  String _plain(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';

  /// Records an issue of the field [key].
  void issue(String key, String reason) => issues.add(
    DesignDataIssue(file: _file, path: '$_prefix$key', reason: reason),
  );

  /// Whether the file has [key]; if not, records that it is required.
  bool _has(String key) {
    if (_values.containsKey(key)) return true;
    issue(key, 'is required');
    return false;
  }
}
