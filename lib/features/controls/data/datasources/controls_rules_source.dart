import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/design_data/data/datasources/rules_file_reader.dart';

/// Reads the rules of the controls from `assets/data/controls_rules.json`.
///
/// Whatever is wrong with the file comes back as issues of that file, all of
/// them together: a file that is missing or is not JSON, one that is not an
/// object, every value that is missing or wrong, and the values that
/// contradict each other (a joystick whose base is not bigger than its thumb,
/// running that is not faster than walking, walking without energy that is
/// faster than walking, a dog whose furthest distance is
/// not bigger than its nearest).
class ControlsRulesSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  ControlsRulesSource({AssetBundle? bundle})
    : _reader = RulesFileReader(
        fileName: 'controls_rules.json',
        bundle: bundle,
      );

  final RulesFileReader _reader;

  /// Path of the rules in the app bundle.
  static const String assetPath = 'assets/data/controls_rules.json';

  /// Loads and checks the rules.
  Future<Either<Failure, ControlsRules>> load() async {
    final read = await _reader.read();
    final fields = read.toNullable();
    if (fields == null) return left(read.getLeft().toNullable()!);

    final baseDp = fields.positiveNumber('joystickBaseDp');
    final thumbDp = fields.positiveNumber('joystickThumbDp');
    final restOpacity = fields.aboveZeroUpToOne('joystickRestOpacity');
    final restZoneDp = fields.positiveNumber('restZoneDp');
    final holdMilliseconds = fields.positiveInt('holdMilliseconds');
    final tapSlopDp = fields.positiveNumber('tapSlopDp');
    final runTilt = fields.aboveZeroUpToOne('runTiltThreshold');
    final walk = fields.positiveNumber('walkTilesPerSecond');
    final run = fields.positiveNumber('runTilesPerSecond');
    final walkTired = fields.positiveNumber('walkTiredTilesPerSecond');
    final cell = fields.positiveNumber('pathCellTiles');
    final stuck = fields.positiveNumber('stuckSeconds');
    final dogMin = fields.positiveNumber('dogMinTiles');
    final dogMax = fields.positiveNumber('dogMaxTiles');
    final dogSpeed = fields.positiveNumber('dogTilesPerSecond');
    final dogRepath = fields.positiveNumber('dogRepathSeconds');

    // Only values that are right on their own are compared.
    if (baseDp != null && thumbDp != null && baseDp <= thumbDp) {
      fields.issue('joystickBaseDp', 'must be bigger than joystickThumbDp');
    }
    if (walk != null && run != null && run <= walk) {
      fields.issue(
        'runTilesPerSecond',
        'must be faster than walkTilesPerSecond',
      );
    }
    if (walk != null && walkTired != null && walkTired > walk) {
      fields.issue(
        'walkTiredTilesPerSecond',
        'must not be faster than walkTilesPerSecond',
      );
    }
    if (dogMin != null && dogMax != null && dogMax <= dogMin) {
      fields.issue('dogMaxTiles', 'must be bigger than dogMinTiles');
    }
    if (fields.hasIssues) return left(fields.failure);

    return right(
      ControlsRules(
        joystickBaseDp: baseDp!,
        joystickThumbDp: thumbDp!,
        joystickRestOpacity: restOpacity!,
        restZoneDp: restZoneDp!,
        holdMilliseconds: holdMilliseconds!,
        tapSlopDp: tapSlopDp!,
        runTiltThreshold: runTilt!,
        walkTilesPerSecond: walk!,
        runTilesPerSecond: run!,
        walkTiredTilesPerSecond: walkTired!,
        pathCellTiles: cell!,
        stuckSeconds: stuck!,
        dogMinTiles: dogMin!,
        dogMaxTiles: dogMax!,
        dogTilesPerSecond: dogSpeed!,
        dogRepathSeconds: dogRepath!,
      ),
    );
  }
}
