import 'package:equatable/equatable.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_rules.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';

/// The ground speed an animation was made for. It is either a number of its
/// own or the value of a rule of the controls (so that a change of the speeds
/// of the game reaches the animation).
class NominalSpeed extends Equatable {
  /// A speed of its own, in tiles per second.
  const NominalSpeed.fixed(double tilesPerSecond)
    : _fixed = tilesPerSecond,
      _controlsRule = null;

  /// The speed of the rule [controlsRule] of the controls.
  const NominalSpeed.fromControls(String controlsRule)
    : _fixed = null,
      _controlsRule = controlsRule;

  /// The rules of the controls that an animation can follow.
  static const controlsRules = [
    'walkTilesPerSecond',
    'runTilesPerSecond',
    'dogTilesPerSecond',
  ];

  final double? _fixed;
  final String? _controlsRule;

  /// The name of the rule of the controls that this follows, if it does.
  String? get controlsRule => _controlsRule;

  /// The speed in tiles per second, given the rules of the [controls].
  double resolve(ControlsRules controls) =>
      _fixed ??
      switch (_controlsRule) {
        'walkTilesPerSecond' => controls.walkTilesPerSecond,
        'runTilesPerSecond' => controls.runTilesPerSecond,
        'dogTilesPerSecond' => controls.dogTilesPerSecond,
        _ => throw StateError('Unknown rule of the controls: $_controlsRule'),
      };

  @override
  List<Object?> get props => [_fixed, _controlsRule];
}

/// One animal that has art: which model it uses, how tall it is and the
/// nominal speed of each of its animations.
class AnimalArt extends Equatable {
  /// Creates the description of the art of an animal.
  const AnimalArt({
    required this.id,
    required this.model,
    required this.heightTiles,
    required this.animations,
  });

  /// Id of the animal (`dog`, `hen`).
  final String id;

  /// Name of the exported model (the folder of its atlas and JSON).
  final String model;

  /// Height of the animal in tiles.
  final double heightTiles;

  /// The nominal speed of each animation, by animation name.
  final Map<String, NominalSpeed> animations;

  /// Whether the animal has the animation [name].
  bool has(String name) => animations.containsKey(name);

  @override
  List<Object?> get props => [id, model, heightTiles, animations];
}

/// The rules of the animals and the art of each one.
class AnimalCatalog extends Equatable {
  /// Creates the catalog.
  const AnimalCatalog({required this.rules, required this.animals});

  /// How animals are drawn and animated.
  final AnimalRules rules;

  /// The animals, in the order of the file.
  final List<AnimalArt> animals;

  /// The art of the animal [id], or null if there is none.
  AnimalArt? byId(String id) {
    for (final animal in animals) {
      if (animal.id == id) return animal;
    }
    return null;
  }

  @override
  List<Object?> get props => [rules, animals];
}
