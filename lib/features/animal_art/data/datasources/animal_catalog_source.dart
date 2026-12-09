import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_art.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_rules.dart';
import 'package:querencia/features/design_data/data/datasources/rules_file_reader.dart';

/// Reads the rules of the animals and the art of each one from
/// `assets/data/animal_art.json`.
///
/// Whatever is wrong comes back as issues of that file, all together: a file
/// that is missing or is not JSON, every value that is missing or wrong, and
/// values that contradict each other (a playback that is not slower at its
/// least than at its most, an animal without idle or walk, a rule of the
/// controls that does not exist, two animals with the same id).
class AnimalCatalogSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  AnimalCatalogSource({AssetBundle? bundle})
    : _reader = RulesFileReader(fileName: 'animal_art.json', bundle: bundle);

  final RulesFileReader _reader;

  /// Names of the animations that an animal can have.
  static const animationNames = ['idle', 'walk', 'run', 'eat'];

  /// Loads and checks the catalog.
  Future<Either<Failure, AnimalCatalog>> load() async {
    final read = await _reader.read();
    final fields = read.toNullable();
    if (fields == null) return left(read.getLeft().toNullable()!);

    final rules = _rules(fields);
    final animals = _animals(fields);
    if (fields.hasIssues) return left(fields.failure);
    return right(AnimalCatalog(rules: rules!, animals: animals!));
  }

  AnimalRules? _rules(RulesFields file) {
    final f = file.nested('rules');
    if (f == null) return null;
    final fps = f.positiveInt('fps');
    final idle = f.positiveNumber('idleBelowTilesPerSecond');
    final min = f.positiveNumber('playbackMin');
    final max = f.positiveNumber('playbackMax');
    final hysteresis = f.numberFromTo(
      'directionHysteresisDegrees',
      min: 0,
      max: 22.5,
    );
    final width = f.positiveNumber('shadowWidthRatio');
    final height = f.aboveZeroUpToOne('shadowHeightRatio');
    final opacity = f.aboveZeroUpToOne('shadowOpacity');
    final margin = f.nonNegativeNumber('cullMarginTiles');
    final stride = f.aboveZeroUpToOne('strideTolerance');
    if (min != null && max != null && max < min) {
      f.issue('playbackMax', 'must not be less than playbackMin');
    }
    if (fps == null ||
        idle == null ||
        min == null ||
        max == null ||
        hysteresis == null ||
        width == null ||
        height == null ||
        opacity == null ||
        margin == null ||
        stride == null ||
        f.hasIssues) {
      return null;
    }
    return AnimalRules(
      fps: fps,
      idleBelowTilesPerSecond: idle,
      playbackMin: min,
      playbackMax: max,
      directionHysteresisDegrees: hysteresis,
      shadowWidthRatio: width,
      shadowHeightRatio: height,
      shadowOpacity: opacity,
      cullMarginTiles: margin,
      strideTolerance: stride,
    );
  }

  List<AnimalArt>? _animals(RulesFields file) {
    final items = file.objects('animals');
    if (items == null) return null;
    final animals = <AnimalArt>[];
    final ids = <String>{};
    for (final f in items) {
      final id = f.nonEmptyString('id');
      final model = f.nonEmptyString('model');
      final height = f.positiveNumber('heightTiles');
      final speeds = _animations(f);
      if (id != null && !ids.add(id)) f.issue('id', 'is repeated: $id');
      if (id != null && model != null && height != null && speeds != null) {
        animals.add(
          AnimalArt(
            id: id,
            model: model,
            heightTiles: height,
            animations: speeds,
          ),
        );
      }
    }
    return animals;
  }

  Map<String, NominalSpeed>? _animations(RulesFields animal) {
    final all = animal.nested('animations');
    if (all == null) return null;
    final speeds = <String, NominalSpeed>{};
    for (final name in all.keys.toList()) {
      if (!animationNames.contains(name)) {
        all.issue(name, 'is not an animation (${animationNames.join(', ')})');
        continue;
      }
      final one = all.nested(name);
      if (one == null) continue;
      final speed = _speed(one);
      if (speed != null) speeds[name] = speed;
    }
    for (final needed in ['idle', 'walk']) {
      if (!speeds.containsKey(needed) && !all.keys.contains(needed)) {
        all.issue(needed, 'is required');
      }
    }
    return speeds;
  }

  NominalSpeed? _speed(RulesFields one) {
    final hasOwn = one.keys.contains('tilesPerSecond');
    final hasRule = one.keys.contains('controlsRule');
    if (hasOwn == hasRule) {
      one.issue('tilesPerSecond', 'give one of tilesPerSecond or controlsRule');
      return null;
    }
    if (hasOwn) {
      final value = one.nonNegativeNumber('tilesPerSecond');
      return value == null ? null : NominalSpeed.fixed(value);
    }
    final rule = one.nonEmptyString('controlsRule');
    if (rule == null) return null;
    if (!NominalSpeed.controlsRules.contains(rule)) {
      one.issue(
        'controlsRule',
        'must be one of ${NominalSpeed.controlsRules.join(', ')}',
      );
      return null;
    }
    return NominalSpeed.fromControls(rule);
  }
}
