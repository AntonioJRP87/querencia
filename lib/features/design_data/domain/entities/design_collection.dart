/// A file of design data: the collections of the game and the time rules.
///
/// Each one has its data in `assets/data/<name>.json` and its schema in
/// `assets/data/schemas/<name>.schema.json`.
enum DesignCollection {
  /// Animals.
  animals('animals'),

  /// Crops.
  crops('crops'),

  /// Recipes.
  recipes('recipes'),

  /// Prices.
  prices('prices'),

  /// Neighbors.
  neighbors('neighbors'),

  /// Schedules.
  schedules('schedules'),

  /// Quests.
  quests('quests'),

  /// The time rules (step, longest absence, autosave interval).
  timeRules('time_rules'),

  /// The map rules (size of the tile, scale of the art, base of the test
  /// object).
  mapRules('map_rules'),

  /// The rules of the controls (joystick, touch, speeds, paths and the test
  /// dog).
  controlsRules('controls_rules'),

  /// The rules of the camera (zoom, delay, central zone and weight of the
  /// dog).
  cameraRules('camera_rules'),

  /// The rules of the action button (reach and cone of the target, margins,
  /// sizes and the action of each kind of object).
  actionRules('action_rules');

  const DesignCollection(this.baseName);

  /// Name of the files of this collection, without extension.
  final String baseName;

  /// Name of the data file.
  String get fileName => '$baseName.json';

  /// Name of the schema file, inside the `schemas` folder.
  String get schemaFileName => '$baseName.schema.json';
}
