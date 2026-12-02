// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SessionStateTable extends SessionState
    with TableInfo<$SessionStateTable, SessionStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastPlayedAtMeta = const VerificationMeta(
    'lastPlayedAt',
  );
  @override
  late final GeneratedColumn<int> lastPlayedAt = GeneratedColumn<int>(
    'last_played_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gameCreatedAtMeta = const VerificationMeta(
    'gameCreatedAt',
  );
  @override
  late final GeneratedColumn<int> gameCreatedAt = GeneratedColumn<int>(
    'game_created_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, lastPlayedAt, gameCreatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('last_played_at')) {
      context.handle(
        _lastPlayedAtMeta,
        lastPlayedAt.isAcceptableOrUnknown(
          data['last_played_at']!,
          _lastPlayedAtMeta,
        ),
      );
    }
    if (data.containsKey('game_created_at')) {
      context.handle(
        _gameCreatedAtMeta,
        gameCreatedAt.isAcceptableOrUnknown(
          data['game_created_at']!,
          _gameCreatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastPlayedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_played_at'],
      ),
      gameCreatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_created_at'],
      ),
    );
  }

  @override
  $SessionStateTable createAlias(String alias) {
    return $SessionStateTable(attachedDatabase, alias);
  }
}

class SessionStateRow extends DataClass implements Insertable<SessionStateRow> {
  /// Always 1: there is a single row.
  final int id;

  /// When the game was last played; null if it never was.
  final int? lastPlayedAt;

  /// When the saved game was created; null while there is no saved game.
  final int? gameCreatedAt;
  const SessionStateRow({
    required this.id,
    this.lastPlayedAt,
    this.gameCreatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || lastPlayedAt != null) {
      map['last_played_at'] = Variable<int>(lastPlayedAt);
    }
    if (!nullToAbsent || gameCreatedAt != null) {
      map['game_created_at'] = Variable<int>(gameCreatedAt);
    }
    return map;
  }

  SessionStateCompanion toCompanion(bool nullToAbsent) {
    return SessionStateCompanion(
      id: Value(id),
      lastPlayedAt: lastPlayedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPlayedAt),
      gameCreatedAt: gameCreatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(gameCreatedAt),
    );
  }

  factory SessionStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionStateRow(
      id: serializer.fromJson<int>(json['id']),
      lastPlayedAt: serializer.fromJson<int?>(json['lastPlayedAt']),
      gameCreatedAt: serializer.fromJson<int?>(json['gameCreatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastPlayedAt': serializer.toJson<int?>(lastPlayedAt),
      'gameCreatedAt': serializer.toJson<int?>(gameCreatedAt),
    };
  }

  SessionStateRow copyWith({
    int? id,
    Value<int?> lastPlayedAt = const Value.absent(),
    Value<int?> gameCreatedAt = const Value.absent(),
  }) => SessionStateRow(
    id: id ?? this.id,
    lastPlayedAt: lastPlayedAt.present ? lastPlayedAt.value : this.lastPlayedAt,
    gameCreatedAt: gameCreatedAt.present
        ? gameCreatedAt.value
        : this.gameCreatedAt,
  );
  SessionStateRow copyWithCompanion(SessionStateCompanion data) {
    return SessionStateRow(
      id: data.id.present ? data.id.value : this.id,
      lastPlayedAt: data.lastPlayedAt.present
          ? data.lastPlayedAt.value
          : this.lastPlayedAt,
      gameCreatedAt: data.gameCreatedAt.present
          ? data.gameCreatedAt.value
          : this.gameCreatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionStateRow(')
          ..write('id: $id, ')
          ..write('lastPlayedAt: $lastPlayedAt, ')
          ..write('gameCreatedAt: $gameCreatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lastPlayedAt, gameCreatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionStateRow &&
          other.id == this.id &&
          other.lastPlayedAt == this.lastPlayedAt &&
          other.gameCreatedAt == this.gameCreatedAt);
}

class SessionStateCompanion extends UpdateCompanion<SessionStateRow> {
  final Value<int> id;
  final Value<int?> lastPlayedAt;
  final Value<int?> gameCreatedAt;
  const SessionStateCompanion({
    this.id = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
    this.gameCreatedAt = const Value.absent(),
  });
  SessionStateCompanion.insert({
    this.id = const Value.absent(),
    this.lastPlayedAt = const Value.absent(),
    this.gameCreatedAt = const Value.absent(),
  });
  static Insertable<SessionStateRow> custom({
    Expression<int>? id,
    Expression<int>? lastPlayedAt,
    Expression<int>? gameCreatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastPlayedAt != null) 'last_played_at': lastPlayedAt,
      if (gameCreatedAt != null) 'game_created_at': gameCreatedAt,
    });
  }

  SessionStateCompanion copyWith({
    Value<int>? id,
    Value<int?>? lastPlayedAt,
    Value<int?>? gameCreatedAt,
  }) {
    return SessionStateCompanion(
      id: id ?? this.id,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      gameCreatedAt: gameCreatedAt ?? this.gameCreatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastPlayedAt.present) {
      map['last_played_at'] = Variable<int>(lastPlayedAt.value);
    }
    if (gameCreatedAt.present) {
      map['game_created_at'] = Variable<int>(gameCreatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionStateCompanion(')
          ..write('id: $id, ')
          ..write('lastPlayedAt: $lastPlayedAt, ')
          ..write('gameCreatedAt: $gameCreatedAt')
          ..write(')'))
        .toString();
  }
}

class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreferencesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, languageCode];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPreferencesRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppPreferencesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreferencesRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      ),
    );
  }

  @override
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreferencesRow extends DataClass
    implements Insertable<AppPreferencesRow> {
  /// Always 1: there is a single row.
  final int id;

  /// `es` or `en`; null means follow the language of the device.
  final String? languageCode;
  const AppPreferencesRow({required this.id, this.languageCode});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || languageCode != null) {
      map['language_code'] = Variable<String>(languageCode);
    }
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(
      id: Value(id),
      languageCode: languageCode == null && nullToAbsent
          ? const Value.absent()
          : Value(languageCode),
    );
  }

  factory AppPreferencesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreferencesRow(
      id: serializer.fromJson<int>(json['id']),
      languageCode: serializer.fromJson<String?>(json['languageCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'languageCode': serializer.toJson<String?>(languageCode),
    };
  }

  AppPreferencesRow copyWith({
    int? id,
    Value<String?> languageCode = const Value.absent(),
  }) => AppPreferencesRow(
    id: id ?? this.id,
    languageCode: languageCode.present ? languageCode.value : this.languageCode,
  );
  AppPreferencesRow copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreferencesRow(
      id: data.id.present ? data.id.value : this.id,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferencesRow(')
          ..write('id: $id, ')
          ..write('languageCode: $languageCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, languageCode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPreferencesRow &&
          other.id == this.id &&
          other.languageCode == this.languageCode);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreferencesRow> {
  final Value<int> id;
  final Value<String?> languageCode;
  const AppPreferencesCompanion({
    this.id = const Value.absent(),
    this.languageCode = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    this.id = const Value.absent(),
    this.languageCode = const Value.absent(),
  });
  static Insertable<AppPreferencesRow> custom({
    Expression<int>? id,
    Expression<String>? languageCode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (languageCode != null) 'language_code': languageCode,
    });
  }

  AppPreferencesCompanion copyWith({
    Value<int>? id,
    Value<String?>? languageCode,
  }) {
    return AppPreferencesCompanion(
      id: id ?? this.id,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('id: $id, ')
          ..write('languageCode: $languageCode')
          ..write(')'))
        .toString();
  }
}

class $DevTimeStateTable extends DevTimeState
    with TableInfo<$DevTimeStateTable, DevTimeStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevTimeStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _speedMeta = const VerificationMeta('speed');
  @override
  late final GeneratedColumn<int> speed = GeneratedColumn<int>(
    'speed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _offsetMillisMeta = const VerificationMeta(
    'offsetMillis',
  );
  @override
  late final GeneratedColumn<int> offsetMillis = GeneratedColumn<int>(
    'offset_millis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, speed, offsetMillis];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dev_time_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<DevTimeStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('speed')) {
      context.handle(
        _speedMeta,
        speed.isAcceptableOrUnknown(data['speed']!, _speedMeta),
      );
    }
    if (data.containsKey('offset_millis')) {
      context.handle(
        _offsetMillisMeta,
        offsetMillis.isAcceptableOrUnknown(
          data['offset_millis']!,
          _offsetMillisMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DevTimeStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DevTimeStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      speed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}speed'],
      )!,
      offsetMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_millis'],
      )!,
    );
  }

  @override
  $DevTimeStateTable createAlias(String alias) {
    return $DevTimeStateTable(attachedDatabase, alias);
  }
}

class DevTimeStateRow extends DataClass implements Insertable<DevTimeStateRow> {
  /// Always 1: there is a single row.
  final int id;

  /// Speed of the game clock: 1, 60 or 1440.
  final int speed;

  /// Game time minus real time, in milliseconds.
  final int offsetMillis;
  const DevTimeStateRow({
    required this.id,
    required this.speed,
    required this.offsetMillis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['speed'] = Variable<int>(speed);
    map['offset_millis'] = Variable<int>(offsetMillis);
    return map;
  }

  DevTimeStateCompanion toCompanion(bool nullToAbsent) {
    return DevTimeStateCompanion(
      id: Value(id),
      speed: Value(speed),
      offsetMillis: Value(offsetMillis),
    );
  }

  factory DevTimeStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DevTimeStateRow(
      id: serializer.fromJson<int>(json['id']),
      speed: serializer.fromJson<int>(json['speed']),
      offsetMillis: serializer.fromJson<int>(json['offsetMillis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'speed': serializer.toJson<int>(speed),
      'offsetMillis': serializer.toJson<int>(offsetMillis),
    };
  }

  DevTimeStateRow copyWith({int? id, int? speed, int? offsetMillis}) =>
      DevTimeStateRow(
        id: id ?? this.id,
        speed: speed ?? this.speed,
        offsetMillis: offsetMillis ?? this.offsetMillis,
      );
  DevTimeStateRow copyWithCompanion(DevTimeStateCompanion data) {
    return DevTimeStateRow(
      id: data.id.present ? data.id.value : this.id,
      speed: data.speed.present ? data.speed.value : this.speed,
      offsetMillis: data.offsetMillis.present
          ? data.offsetMillis.value
          : this.offsetMillis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DevTimeStateRow(')
          ..write('id: $id, ')
          ..write('speed: $speed, ')
          ..write('offsetMillis: $offsetMillis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, speed, offsetMillis);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DevTimeStateRow &&
          other.id == this.id &&
          other.speed == this.speed &&
          other.offsetMillis == this.offsetMillis);
}

class DevTimeStateCompanion extends UpdateCompanion<DevTimeStateRow> {
  final Value<int> id;
  final Value<int> speed;
  final Value<int> offsetMillis;
  const DevTimeStateCompanion({
    this.id = const Value.absent(),
    this.speed = const Value.absent(),
    this.offsetMillis = const Value.absent(),
  });
  DevTimeStateCompanion.insert({
    this.id = const Value.absent(),
    this.speed = const Value.absent(),
    this.offsetMillis = const Value.absent(),
  });
  static Insertable<DevTimeStateRow> custom({
    Expression<int>? id,
    Expression<int>? speed,
    Expression<int>? offsetMillis,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (speed != null) 'speed': speed,
      if (offsetMillis != null) 'offset_millis': offsetMillis,
    });
  }

  DevTimeStateCompanion copyWith({
    Value<int>? id,
    Value<int>? speed,
    Value<int>? offsetMillis,
  }) {
    return DevTimeStateCompanion(
      id: id ?? this.id,
      speed: speed ?? this.speed,
      offsetMillis: offsetMillis ?? this.offsetMillis,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (speed.present) {
      map['speed'] = Variable<int>(speed.value);
    }
    if (offsetMillis.present) {
      map['offset_millis'] = Variable<int>(offsetMillis.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevTimeStateCompanion(')
          ..write('id: $id, ')
          ..write('speed: $speed, ')
          ..write('offsetMillis: $offsetMillis')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SessionStateTable sessionState = $SessionStateTable(this);
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  late final $DevTimeStateTable devTimeState = $DevTimeStateTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sessionState,
    appPreferences,
    devTimeState,
  ];
}

typedef $$SessionStateTableCreateCompanionBuilder =
    SessionStateCompanion Function({
      Value<int> id,
      Value<int?> lastPlayedAt,
      Value<int?> gameCreatedAt,
    });
typedef $$SessionStateTableUpdateCompanionBuilder =
    SessionStateCompanion Function({
      Value<int> id,
      Value<int?> lastPlayedAt,
      Value<int?> gameCreatedAt,
    });

class $$SessionStateTableFilterComposer
    extends Composer<_$AppDatabase, $SessionStateTable> {
  $$SessionStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gameCreatedAt => $composableBuilder(
    column: $table.gameCreatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionStateTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionStateTable> {
  $$SessionStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gameCreatedAt => $composableBuilder(
    column: $table.gameCreatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionStateTable> {
  $$SessionStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lastPlayedAt => $composableBuilder(
    column: $table.lastPlayedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gameCreatedAt => $composableBuilder(
    column: $table.gameCreatedAt,
    builder: (column) => column,
  );
}

class $$SessionStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionStateTable,
          SessionStateRow,
          $$SessionStateTableFilterComposer,
          $$SessionStateTableOrderingComposer,
          $$SessionStateTableAnnotationComposer,
          $$SessionStateTableCreateCompanionBuilder,
          $$SessionStateTableUpdateCompanionBuilder,
          (
            SessionStateRow,
            BaseReferences<_$AppDatabase, $SessionStateTable, SessionStateRow>,
          ),
          SessionStateRow,
          PrefetchHooks Function()
        > {
  $$SessionStateTableTableManager(_$AppDatabase db, $SessionStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> lastPlayedAt = const Value.absent(),
                Value<int?> gameCreatedAt = const Value.absent(),
              }) => SessionStateCompanion(
                id: id,
                lastPlayedAt: lastPlayedAt,
                gameCreatedAt: gameCreatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> lastPlayedAt = const Value.absent(),
                Value<int?> gameCreatedAt = const Value.absent(),
              }) => SessionStateCompanion.insert(
                id: id,
                lastPlayedAt: lastPlayedAt,
                gameCreatedAt: gameCreatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SessionStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionStateTable,
      SessionStateRow,
      $$SessionStateTableFilterComposer,
      $$SessionStateTableOrderingComposer,
      $$SessionStateTableAnnotationComposer,
      $$SessionStateTableCreateCompanionBuilder,
      $$SessionStateTableUpdateCompanionBuilder,
      (
        SessionStateRow,
        BaseReferences<_$AppDatabase, $SessionStateTable, SessionStateRow>,
      ),
      SessionStateRow,
      PrefetchHooks Function()
    >;
typedef $$AppPreferencesTableCreateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<int> id,
      Value<String?> languageCode,
    });
typedef $$AppPreferencesTableUpdateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<int> id,
      Value<String?> languageCode,
    });

class $$AppPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );
}

class $$AppPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppPreferencesTable,
          AppPreferencesRow,
          $$AppPreferencesTableFilterComposer,
          $$AppPreferencesTableOrderingComposer,
          $$AppPreferencesTableAnnotationComposer,
          $$AppPreferencesTableCreateCompanionBuilder,
          $$AppPreferencesTableUpdateCompanionBuilder,
          (
            AppPreferencesRow,
            BaseReferences<
              _$AppDatabase,
              $AppPreferencesTable,
              AppPreferencesRow
            >,
          ),
          AppPreferencesRow,
          PrefetchHooks Function()
        > {
  $$AppPreferencesTableTableManager(
    _$AppDatabase db,
    $AppPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> languageCode = const Value.absent(),
              }) => AppPreferencesCompanion(id: id, languageCode: languageCode),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> languageCode = const Value.absent(),
              }) => AppPreferencesCompanion.insert(
                id: id,
                languageCode: languageCode,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppPreferencesTable,
      AppPreferencesRow,
      $$AppPreferencesTableFilterComposer,
      $$AppPreferencesTableOrderingComposer,
      $$AppPreferencesTableAnnotationComposer,
      $$AppPreferencesTableCreateCompanionBuilder,
      $$AppPreferencesTableUpdateCompanionBuilder,
      (
        AppPreferencesRow,
        BaseReferences<_$AppDatabase, $AppPreferencesTable, AppPreferencesRow>,
      ),
      AppPreferencesRow,
      PrefetchHooks Function()
    >;
typedef $$DevTimeStateTableCreateCompanionBuilder =
    DevTimeStateCompanion Function({
      Value<int> id,
      Value<int> speed,
      Value<int> offsetMillis,
    });
typedef $$DevTimeStateTableUpdateCompanionBuilder =
    DevTimeStateCompanion Function({
      Value<int> id,
      Value<int> speed,
      Value<int> offsetMillis,
    });

class $$DevTimeStateTableFilterComposer
    extends Composer<_$AppDatabase, $DevTimeStateTable> {
  $$DevTimeStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offsetMillis => $composableBuilder(
    column: $table.offsetMillis,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DevTimeStateTableOrderingComposer
    extends Composer<_$AppDatabase, $DevTimeStateTable> {
  $$DevTimeStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offsetMillis => $composableBuilder(
    column: $table.offsetMillis,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DevTimeStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $DevTimeStateTable> {
  $$DevTimeStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get speed =>
      $composableBuilder(column: $table.speed, builder: (column) => column);

  GeneratedColumn<int> get offsetMillis => $composableBuilder(
    column: $table.offsetMillis,
    builder: (column) => column,
  );
}

class $$DevTimeStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DevTimeStateTable,
          DevTimeStateRow,
          $$DevTimeStateTableFilterComposer,
          $$DevTimeStateTableOrderingComposer,
          $$DevTimeStateTableAnnotationComposer,
          $$DevTimeStateTableCreateCompanionBuilder,
          $$DevTimeStateTableUpdateCompanionBuilder,
          (
            DevTimeStateRow,
            BaseReferences<_$AppDatabase, $DevTimeStateTable, DevTimeStateRow>,
          ),
          DevTimeStateRow,
          PrefetchHooks Function()
        > {
  $$DevTimeStateTableTableManager(_$AppDatabase db, $DevTimeStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevTimeStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevTimeStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevTimeStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> speed = const Value.absent(),
                Value<int> offsetMillis = const Value.absent(),
              }) => DevTimeStateCompanion(
                id: id,
                speed: speed,
                offsetMillis: offsetMillis,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> speed = const Value.absent(),
                Value<int> offsetMillis = const Value.absent(),
              }) => DevTimeStateCompanion.insert(
                id: id,
                speed: speed,
                offsetMillis: offsetMillis,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DevTimeStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DevTimeStateTable,
      DevTimeStateRow,
      $$DevTimeStateTableFilterComposer,
      $$DevTimeStateTableOrderingComposer,
      $$DevTimeStateTableAnnotationComposer,
      $$DevTimeStateTableCreateCompanionBuilder,
      $$DevTimeStateTableUpdateCompanionBuilder,
      (
        DevTimeStateRow,
        BaseReferences<_$AppDatabase, $DevTimeStateTable, DevTimeStateRow>,
      ),
      DevTimeStateRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SessionStateTableTableManager get sessionState =>
      $$SessionStateTableTableManager(_db, _db.sessionState);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
  $$DevTimeStateTableTableManager get devTimeState =>
      $$DevTimeStateTableTableManager(_db, _db.devTimeState);
}
