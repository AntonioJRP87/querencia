import 'package:drift/drift.dart';

/// Dates are stored as milliseconds since 1970 in UTC. The game clock gives
/// local time, so the repositories convert when they write and read.
///
/// Every table has a single row with id 1. Writers must set the id explicitly:
/// SQLite ignores the default of an integer primary key when it is omitted and
/// numbers the row itself.

/// What the game remembers between two sessions. A single row.
@DataClassName('SessionStateRow')
class SessionState extends Table {
  /// Always 1: there is a single row.
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// When the game was last played; null if it never was.
  IntColumn get lastPlayedAt => integer().nullable()();

  /// When the saved game was created; null while there is no saved game.
  IntColumn get gameCreatedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

/// The choices of the player. A single row.
@DataClassName('AppPreferencesRow')
class AppPreferences extends Table {
  /// Always 1: there is a single row.
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// `es` or `en`; null means follow the language of the device.
  TextColumn get languageCode => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

/// The accelerated time of the dev tools. A single row.
///
/// The table exists in every flavor because there is a single schema, but only
/// the dev flavor writes to it.
@DataClassName('DevTimeStateRow')
class DevTimeState extends Table {
  /// Always 1: there is a single row.
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Speed of the game clock: 1, 60 or 1440.
  IntColumn get speed => integer().withDefault(const Constant(1))();

  /// Game time minus real time, in milliseconds.
  IntColumn get offsetMillis => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

/// The saved game of the world: its seed and when it was created (spec 009).
/// A single row, written the first time the game opens.
@DataClassName('GameSaveRow')
class GameSave extends Table {
  /// Always 1: there is a single row.
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Seed of the weather of the game, of 32 bits.
  IntColumn get seed => integer()();

  /// When the game was created.
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

/// The choices about the world (spec 009). A single row.
@DataClassName('WorldPreferencesRow')
class WorldPreferences extends Table {
  /// Always 1: there is a single row.
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// `north` or `south`; null means automatic (by the region of the device).
  TextColumn get hemisphere => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

/// The weather days already resolved (spec 009): once a day has been seen
/// or used, its weather does not change again.
@DataClassName('WeatherDayRow')
class WeatherDays extends Table {
  /// The date on which the weather day starts, as days since 1970-01-01.
  IntColumn get dayNumber => integer()();

  /// The season of the weather day (`spring`, `summer`, `autumn`, `winter`).
  TextColumn get season => text()();

  /// The weather from 06:00 (a name of the weather, such as `rain`).
  TextColumn get morning => text()();

  /// The weather of the afternoon, if the day changes.
  TextColumn get afternoon => text().nullable()();

  /// Minute of the day at which the weather changes, if it does.
  IntColumn get changeMinute => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {dayNumber};
}
