import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/design_data/data/datasources/rules_file_reader.dart';

/// Reads the rules of the action button from `assets/data/action_rules.json`.
///
/// Whatever is wrong with the file comes back as issues of that file, all of
/// them together: a file that is missing or is not JSON, one that is not an
/// object, every value that is missing or wrong, and the values that
/// contradict each other (a hole smaller than the button, two actions for the
/// same object).
class ActionRulesSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  ActionRulesSource({AssetBundle? bundle})
    : _reader = RulesFileReader(fileName: 'action_rules.json', bundle: bundle);

  final RulesFileReader _reader;

  /// Path of the rules in the app bundle.
  static const String assetPath = 'assets/data/action_rules.json';

  /// Loads and checks the rules.
  Future<Either<Failure, ActionRules>> load() async {
    final read = await _reader.read();
    final fields = read.toNullable();
    if (fields == null) return left(read.getLeft().toNullable()!);

    final reach = fields.positiveNumber('reachTiles');
    final animalReach = fields.positiveNumber('animalReachTiles');
    final cone = fields.numberFromTo('coneDegrees', min: 1, max: 360);
    final margin = fields.nonNegativeNumber('switchMarginTiles');
    final tie = fields.nonNegativeNumber('tieTiles');
    final minSwitch = fields.nonNegativeInt('minSwitchMilliseconds');
    final radius = fields.positiveNumber('footprintRadiusTiles');
    final minTilt = fields.fromZeroToOne('facingMinTilt');
    final holeDp = fields.positiveNumber('holeDp');
    final buttonDp = fields.positiveNumber('buttonDp');
    final press = fields.positiveInt('pressMilliseconds');
    final blink = fields.positiveInt('blinkMilliseconds');
    final contour = fields.positiveNumber('contourDp');
    final idleOpacity = fields.aboveZeroUpToOne('idleOpacity');
    final useAction = _label(fields, fields.object('useAction'));
    final actions = _actions(fields, fields.list('actions'));

    // Only values that are right on their own are compared.
    if (holeDp != null && buttonDp != null && holeDp < buttonDp) {
      fields.issue('holeDp', 'must not be smaller than buttonDp');
    }
    if (fields.hasIssues) return left(fields.failure);

    return right(
      ActionRules(
        reachTiles: reach!,
        animalReachTiles: animalReach!,
        coneDegrees: cone!,
        switchMarginTiles: margin!,
        tieTiles: tie!,
        minSwitchMilliseconds: minSwitch!,
        footprintRadiusTiles: radius!,
        facingMinTilt: minTilt!,
        holeDp: holeDp!,
        buttonDp: buttonDp!,
        pressMilliseconds: press!,
        blinkMilliseconds: blink!,
        contourDp: contour!,
        idleOpacity: idleOpacity!,
        useAction: useAction!,
        actions: actions!,
      ),
    );
  }

  ActionLabel? _label(RulesFields fields, Map<String, Object?>? values) {
    if (values == null) return null;
    final id = _text(fields, values, 'useAction', 'id');
    final textKey = _text(fields, values, 'useAction', 'textKey');
    if (id == null || textKey == null) return null;
    return ActionLabel(id: id, textKey: textKey);
  }

  List<ActionDefinition>? _actions(RulesFields fields, List<Object?>? items) {
    if (items == null) return null;
    final actions = <ActionDefinition>[];
    final names = <String>{};
    var valid = true;
    for (var i = 0; i < items.length; i++) {
      final path = 'actions[$i]';
      final item = items[i];
      if (item is! Map<String, Object?>) {
        fields.issue(path, 'must be an object');
        valid = false;
        continue;
      }
      final objectName = _text(fields, item, path, 'objectName');
      final id = _text(fields, item, path, 'id');
      final textKey = _text(fields, item, path, 'textKey');
      final reach = _reach(fields, item, path);
      if (objectName != null && !names.add(objectName)) {
        fields.issue('$path.objectName', 'is repeated');
        valid = false;
      }
      if (objectName == null ||
          id == null ||
          textKey == null ||
          reach == null) {
        valid = false;
        continue;
      }
      actions.add(
        ActionDefinition(
          objectName: objectName,
          id: id,
          textKey: textKey,
          reach: reach,
        ),
      );
    }
    return valid ? actions : null;
  }

  ActionReach? _reach(
    RulesFields fields,
    Map<String, Object?> item,
    String path,
  ) {
    if (!item.containsKey('reach')) {
      fields.issue('$path.reach', 'is required');
      return null;
    }
    final value = item['reach'];
    for (final reach in ActionReach.values) {
      if (value == reach.name) return reach;
    }
    fields.issue('$path.reach', 'must be "object" or "animal"');
    return null;
  }

  /// A text that is not empty (blanks do not count).
  String? _text(
    RulesFields fields,
    Map<String, Object?> values,
    String path,
    String key,
  ) {
    if (!values.containsKey(key)) {
      fields.issue('$path.$key', 'is required');
      return null;
    }
    final value = values[key];
    if (value is String && value.trim().isNotEmpty) return value;
    fields.issue('$path.$key', 'must be a non-empty text');
    return null;
  }
}
