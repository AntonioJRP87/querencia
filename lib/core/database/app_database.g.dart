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

class $GameSaveTable extends GameSave
    with TableInfo<$GameSaveTable, GameSaveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameSaveTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _seedMeta = const VerificationMeta('seed');
  @override
  late final GeneratedColumn<int> seed = GeneratedColumn<int>(
    'seed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, seed, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_save';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameSaveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('seed')) {
      context.handle(
        _seedMeta,
        seed.isAcceptableOrUnknown(data['seed']!, _seedMeta),
      );
    } else if (isInserting) {
      context.missing(_seedMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GameSaveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameSaveRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      seed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $GameSaveTable createAlias(String alias) {
    return $GameSaveTable(attachedDatabase, alias);
  }
}

class GameSaveRow extends DataClass implements Insertable<GameSaveRow> {
  /// Always 1: there is a single row.
  final int id;

  /// Seed of the weather of the game, of 32 bits.
  final int seed;

  /// When the game was created.
  final int createdAt;
  const GameSaveRow({
    required this.id,
    required this.seed,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['seed'] = Variable<int>(seed);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  GameSaveCompanion toCompanion(bool nullToAbsent) {
    return GameSaveCompanion(
      id: Value(id),
      seed: Value(seed),
      createdAt: Value(createdAt),
    );
  }

  factory GameSaveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameSaveRow(
      id: serializer.fromJson<int>(json['id']),
      seed: serializer.fromJson<int>(json['seed']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'seed': serializer.toJson<int>(seed),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  GameSaveRow copyWith({int? id, int? seed, int? createdAt}) => GameSaveRow(
    id: id ?? this.id,
    seed: seed ?? this.seed,
    createdAt: createdAt ?? this.createdAt,
  );
  GameSaveRow copyWithCompanion(GameSaveCompanion data) {
    return GameSaveRow(
      id: data.id.present ? data.id.value : this.id,
      seed: data.seed.present ? data.seed.value : this.seed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameSaveRow(')
          ..write('id: $id, ')
          ..write('seed: $seed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, seed, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameSaveRow &&
          other.id == this.id &&
          other.seed == this.seed &&
          other.createdAt == this.createdAt);
}

class GameSaveCompanion extends UpdateCompanion<GameSaveRow> {
  final Value<int> id;
  final Value<int> seed;
  final Value<int> createdAt;
  const GameSaveCompanion({
    this.id = const Value.absent(),
    this.seed = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  GameSaveCompanion.insert({
    this.id = const Value.absent(),
    required int seed,
    required int createdAt,
  }) : seed = Value(seed),
       createdAt = Value(createdAt);
  static Insertable<GameSaveRow> custom({
    Expression<int>? id,
    Expression<int>? seed,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (seed != null) 'seed': seed,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  GameSaveCompanion copyWith({
    Value<int>? id,
    Value<int>? seed,
    Value<int>? createdAt,
  }) {
    return GameSaveCompanion(
      id: id ?? this.id,
      seed: seed ?? this.seed,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (seed.present) {
      map['seed'] = Variable<int>(seed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameSaveCompanion(')
          ..write('id: $id, ')
          ..write('seed: $seed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WorldPreferencesTable extends WorldPreferences
    with TableInfo<$WorldPreferencesTable, WorldPreferencesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorldPreferencesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _hemisphereMeta = const VerificationMeta(
    'hemisphere',
  );
  @override
  late final GeneratedColumn<String> hemisphere = GeneratedColumn<String>(
    'hemisphere',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, hemisphere];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'world_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorldPreferencesRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('hemisphere')) {
      context.handle(
        _hemisphereMeta,
        hemisphere.isAcceptableOrUnknown(data['hemisphere']!, _hemisphereMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorldPreferencesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorldPreferencesRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      hemisphere: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hemisphere'],
      ),
    );
  }

  @override
  $WorldPreferencesTable createAlias(String alias) {
    return $WorldPreferencesTable(attachedDatabase, alias);
  }
}

class WorldPreferencesRow extends DataClass
    implements Insertable<WorldPreferencesRow> {
  /// Always 1: there is a single row.
  final int id;

  /// `north` or `south`; null means automatic (by the region of the device).
  final String? hemisphere;
  const WorldPreferencesRow({required this.id, this.hemisphere});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || hemisphere != null) {
      map['hemisphere'] = Variable<String>(hemisphere);
    }
    return map;
  }

  WorldPreferencesCompanion toCompanion(bool nullToAbsent) {
    return WorldPreferencesCompanion(
      id: Value(id),
      hemisphere: hemisphere == null && nullToAbsent
          ? const Value.absent()
          : Value(hemisphere),
    );
  }

  factory WorldPreferencesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorldPreferencesRow(
      id: serializer.fromJson<int>(json['id']),
      hemisphere: serializer.fromJson<String?>(json['hemisphere']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'hemisphere': serializer.toJson<String?>(hemisphere),
    };
  }

  WorldPreferencesRow copyWith({
    int? id,
    Value<String?> hemisphere = const Value.absent(),
  }) => WorldPreferencesRow(
    id: id ?? this.id,
    hemisphere: hemisphere.present ? hemisphere.value : this.hemisphere,
  );
  WorldPreferencesRow copyWithCompanion(WorldPreferencesCompanion data) {
    return WorldPreferencesRow(
      id: data.id.present ? data.id.value : this.id,
      hemisphere: data.hemisphere.present
          ? data.hemisphere.value
          : this.hemisphere,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorldPreferencesRow(')
          ..write('id: $id, ')
          ..write('hemisphere: $hemisphere')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, hemisphere);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorldPreferencesRow &&
          other.id == this.id &&
          other.hemisphere == this.hemisphere);
}

class WorldPreferencesCompanion extends UpdateCompanion<WorldPreferencesRow> {
  final Value<int> id;
  final Value<String?> hemisphere;
  const WorldPreferencesCompanion({
    this.id = const Value.absent(),
    this.hemisphere = const Value.absent(),
  });
  WorldPreferencesCompanion.insert({
    this.id = const Value.absent(),
    this.hemisphere = const Value.absent(),
  });
  static Insertable<WorldPreferencesRow> custom({
    Expression<int>? id,
    Expression<String>? hemisphere,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (hemisphere != null) 'hemisphere': hemisphere,
    });
  }

  WorldPreferencesCompanion copyWith({
    Value<int>? id,
    Value<String?>? hemisphere,
  }) {
    return WorldPreferencesCompanion(
      id: id ?? this.id,
      hemisphere: hemisphere ?? this.hemisphere,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (hemisphere.present) {
      map['hemisphere'] = Variable<String>(hemisphere.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorldPreferencesCompanion(')
          ..write('id: $id, ')
          ..write('hemisphere: $hemisphere')
          ..write(')'))
        .toString();
  }
}

class $WeatherDaysTable extends WeatherDays
    with TableInfo<$WeatherDaysTable, WeatherDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeatherDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayNumberMeta = const VerificationMeta(
    'dayNumber',
  );
  @override
  late final GeneratedColumn<int> dayNumber = GeneratedColumn<int>(
    'day_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seasonMeta = const VerificationMeta('season');
  @override
  late final GeneratedColumn<String> season = GeneratedColumn<String>(
    'season',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _morningMeta = const VerificationMeta(
    'morning',
  );
  @override
  late final GeneratedColumn<String> morning = GeneratedColumn<String>(
    'morning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _afternoonMeta = const VerificationMeta(
    'afternoon',
  );
  @override
  late final GeneratedColumn<String> afternoon = GeneratedColumn<String>(
    'afternoon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _changeMinuteMeta = const VerificationMeta(
    'changeMinute',
  );
  @override
  late final GeneratedColumn<int> changeMinute = GeneratedColumn<int>(
    'change_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    dayNumber,
    season,
    morning,
    afternoon,
    changeMinute,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weather_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeatherDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day_number')) {
      context.handle(
        _dayNumberMeta,
        dayNumber.isAcceptableOrUnknown(data['day_number']!, _dayNumberMeta),
      );
    }
    if (data.containsKey('season')) {
      context.handle(
        _seasonMeta,
        season.isAcceptableOrUnknown(data['season']!, _seasonMeta),
      );
    } else if (isInserting) {
      context.missing(_seasonMeta);
    }
    if (data.containsKey('morning')) {
      context.handle(
        _morningMeta,
        morning.isAcceptableOrUnknown(data['morning']!, _morningMeta),
      );
    } else if (isInserting) {
      context.missing(_morningMeta);
    }
    if (data.containsKey('afternoon')) {
      context.handle(
        _afternoonMeta,
        afternoon.isAcceptableOrUnknown(data['afternoon']!, _afternoonMeta),
      );
    }
    if (data.containsKey('change_minute')) {
      context.handle(
        _changeMinuteMeta,
        changeMinute.isAcceptableOrUnknown(
          data['change_minute']!,
          _changeMinuteMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dayNumber};
  @override
  WeatherDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeatherDayRow(
      dayNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_number'],
      )!,
      season: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}season'],
      )!,
      morning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}morning'],
      )!,
      afternoon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}afternoon'],
      ),
      changeMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}change_minute'],
      ),
    );
  }

  @override
  $WeatherDaysTable createAlias(String alias) {
    return $WeatherDaysTable(attachedDatabase, alias);
  }
}

class WeatherDayRow extends DataClass implements Insertable<WeatherDayRow> {
  /// The date on which the weather day starts, as days since 1970-01-01.
  final int dayNumber;

  /// The season of the weather day (`spring`, `summer`, `autumn`, `winter`).
  final String season;

  /// The weather from 06:00 (a name of the weather, such as `rain`).
  final String morning;

  /// The weather of the afternoon, if the day changes.
  final String? afternoon;

  /// Minute of the day at which the weather changes, if it does.
  final int? changeMinute;
  const WeatherDayRow({
    required this.dayNumber,
    required this.season,
    required this.morning,
    this.afternoon,
    this.changeMinute,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day_number'] = Variable<int>(dayNumber);
    map['season'] = Variable<String>(season);
    map['morning'] = Variable<String>(morning);
    if (!nullToAbsent || afternoon != null) {
      map['afternoon'] = Variable<String>(afternoon);
    }
    if (!nullToAbsent || changeMinute != null) {
      map['change_minute'] = Variable<int>(changeMinute);
    }
    return map;
  }

  WeatherDaysCompanion toCompanion(bool nullToAbsent) {
    return WeatherDaysCompanion(
      dayNumber: Value(dayNumber),
      season: Value(season),
      morning: Value(morning),
      afternoon: afternoon == null && nullToAbsent
          ? const Value.absent()
          : Value(afternoon),
      changeMinute: changeMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(changeMinute),
    );
  }

  factory WeatherDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeatherDayRow(
      dayNumber: serializer.fromJson<int>(json['dayNumber']),
      season: serializer.fromJson<String>(json['season']),
      morning: serializer.fromJson<String>(json['morning']),
      afternoon: serializer.fromJson<String?>(json['afternoon']),
      changeMinute: serializer.fromJson<int?>(json['changeMinute']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dayNumber': serializer.toJson<int>(dayNumber),
      'season': serializer.toJson<String>(season),
      'morning': serializer.toJson<String>(morning),
      'afternoon': serializer.toJson<String?>(afternoon),
      'changeMinute': serializer.toJson<int?>(changeMinute),
    };
  }

  WeatherDayRow copyWith({
    int? dayNumber,
    String? season,
    String? morning,
    Value<String?> afternoon = const Value.absent(),
    Value<int?> changeMinute = const Value.absent(),
  }) => WeatherDayRow(
    dayNumber: dayNumber ?? this.dayNumber,
    season: season ?? this.season,
    morning: morning ?? this.morning,
    afternoon: afternoon.present ? afternoon.value : this.afternoon,
    changeMinute: changeMinute.present ? changeMinute.value : this.changeMinute,
  );
  WeatherDayRow copyWithCompanion(WeatherDaysCompanion data) {
    return WeatherDayRow(
      dayNumber: data.dayNumber.present ? data.dayNumber.value : this.dayNumber,
      season: data.season.present ? data.season.value : this.season,
      morning: data.morning.present ? data.morning.value : this.morning,
      afternoon: data.afternoon.present ? data.afternoon.value : this.afternoon,
      changeMinute: data.changeMinute.present
          ? data.changeMinute.value
          : this.changeMinute,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeatherDayRow(')
          ..write('dayNumber: $dayNumber, ')
          ..write('season: $season, ')
          ..write('morning: $morning, ')
          ..write('afternoon: $afternoon, ')
          ..write('changeMinute: $changeMinute')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(dayNumber, season, morning, afternoon, changeMinute);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeatherDayRow &&
          other.dayNumber == this.dayNumber &&
          other.season == this.season &&
          other.morning == this.morning &&
          other.afternoon == this.afternoon &&
          other.changeMinute == this.changeMinute);
}

class WeatherDaysCompanion extends UpdateCompanion<WeatherDayRow> {
  final Value<int> dayNumber;
  final Value<String> season;
  final Value<String> morning;
  final Value<String?> afternoon;
  final Value<int?> changeMinute;
  const WeatherDaysCompanion({
    this.dayNumber = const Value.absent(),
    this.season = const Value.absent(),
    this.morning = const Value.absent(),
    this.afternoon = const Value.absent(),
    this.changeMinute = const Value.absent(),
  });
  WeatherDaysCompanion.insert({
    this.dayNumber = const Value.absent(),
    required String season,
    required String morning,
    this.afternoon = const Value.absent(),
    this.changeMinute = const Value.absent(),
  }) : season = Value(season),
       morning = Value(morning);
  static Insertable<WeatherDayRow> custom({
    Expression<int>? dayNumber,
    Expression<String>? season,
    Expression<String>? morning,
    Expression<String>? afternoon,
    Expression<int>? changeMinute,
  }) {
    return RawValuesInsertable({
      if (dayNumber != null) 'day_number': dayNumber,
      if (season != null) 'season': season,
      if (morning != null) 'morning': morning,
      if (afternoon != null) 'afternoon': afternoon,
      if (changeMinute != null) 'change_minute': changeMinute,
    });
  }

  WeatherDaysCompanion copyWith({
    Value<int>? dayNumber,
    Value<String>? season,
    Value<String>? morning,
    Value<String?>? afternoon,
    Value<int?>? changeMinute,
  }) {
    return WeatherDaysCompanion(
      dayNumber: dayNumber ?? this.dayNumber,
      season: season ?? this.season,
      morning: morning ?? this.morning,
      afternoon: afternoon ?? this.afternoon,
      changeMinute: changeMinute ?? this.changeMinute,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dayNumber.present) {
      map['day_number'] = Variable<int>(dayNumber.value);
    }
    if (season.present) {
      map['season'] = Variable<String>(season.value);
    }
    if (morning.present) {
      map['morning'] = Variable<String>(morning.value);
    }
    if (afternoon.present) {
      map['afternoon'] = Variable<String>(afternoon.value);
    }
    if (changeMinute.present) {
      map['change_minute'] = Variable<int>(changeMinute.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeatherDaysCompanion(')
          ..write('dayNumber: $dayNumber, ')
          ..write('season: $season, ')
          ..write('morning: $morning, ')
          ..write('afternoon: $afternoon, ')
          ..write('changeMinute: $changeMinute')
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
  late final $GameSaveTable gameSave = $GameSaveTable(this);
  late final $WorldPreferencesTable worldPreferences = $WorldPreferencesTable(
    this,
  );
  late final $WeatherDaysTable weatherDays = $WeatherDaysTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sessionState,
    appPreferences,
    devTimeState,
    gameSave,
    worldPreferences,
    weatherDays,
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
typedef $$GameSaveTableCreateCompanionBuilder =
    GameSaveCompanion Function({
      Value<int> id,
      required int seed,
      required int createdAt,
    });
typedef $$GameSaveTableUpdateCompanionBuilder =
    GameSaveCompanion Function({
      Value<int> id,
      Value<int> seed,
      Value<int> createdAt,
    });

class $$GameSaveTableFilterComposer
    extends Composer<_$AppDatabase, $GameSaveTable> {
  $$GameSaveTableFilterComposer({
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

  ColumnFilters<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GameSaveTableOrderingComposer
    extends Composer<_$AppDatabase, $GameSaveTable> {
  $$GameSaveTableOrderingComposer({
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

  ColumnOrderings<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GameSaveTableAnnotationComposer
    extends Composer<_$AppDatabase, $GameSaveTable> {
  $$GameSaveTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get seed =>
      $composableBuilder(column: $table.seed, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$GameSaveTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GameSaveTable,
          GameSaveRow,
          $$GameSaveTableFilterComposer,
          $$GameSaveTableOrderingComposer,
          $$GameSaveTableAnnotationComposer,
          $$GameSaveTableCreateCompanionBuilder,
          $$GameSaveTableUpdateCompanionBuilder,
          (
            GameSaveRow,
            BaseReferences<_$AppDatabase, $GameSaveTable, GameSaveRow>,
          ),
          GameSaveRow,
          PrefetchHooks Function()
        > {
  $$GameSaveTableTableManager(_$AppDatabase db, $GameSaveTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameSaveTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameSaveTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameSaveTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> seed = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => GameSaveCompanion(id: id, seed: seed, createdAt: createdAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int seed,
                required int createdAt,
              }) => GameSaveCompanion.insert(
                id: id,
                seed: seed,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GameSaveTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GameSaveTable,
      GameSaveRow,
      $$GameSaveTableFilterComposer,
      $$GameSaveTableOrderingComposer,
      $$GameSaveTableAnnotationComposer,
      $$GameSaveTableCreateCompanionBuilder,
      $$GameSaveTableUpdateCompanionBuilder,
      (GameSaveRow, BaseReferences<_$AppDatabase, $GameSaveTable, GameSaveRow>),
      GameSaveRow,
      PrefetchHooks Function()
    >;
typedef $$WorldPreferencesTableCreateCompanionBuilder =
    WorldPreferencesCompanion Function({
      Value<int> id,
      Value<String?> hemisphere,
    });
typedef $$WorldPreferencesTableUpdateCompanionBuilder =
    WorldPreferencesCompanion Function({
      Value<int> id,
      Value<String?> hemisphere,
    });

class $$WorldPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $WorldPreferencesTable> {
  $$WorldPreferencesTableFilterComposer({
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

  ColumnFilters<String> get hemisphere => $composableBuilder(
    column: $table.hemisphere,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorldPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $WorldPreferencesTable> {
  $$WorldPreferencesTableOrderingComposer({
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

  ColumnOrderings<String> get hemisphere => $composableBuilder(
    column: $table.hemisphere,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorldPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorldPreferencesTable> {
  $$WorldPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get hemisphere => $composableBuilder(
    column: $table.hemisphere,
    builder: (column) => column,
  );
}

class $$WorldPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorldPreferencesTable,
          WorldPreferencesRow,
          $$WorldPreferencesTableFilterComposer,
          $$WorldPreferencesTableOrderingComposer,
          $$WorldPreferencesTableAnnotationComposer,
          $$WorldPreferencesTableCreateCompanionBuilder,
          $$WorldPreferencesTableUpdateCompanionBuilder,
          (
            WorldPreferencesRow,
            BaseReferences<
              _$AppDatabase,
              $WorldPreferencesTable,
              WorldPreferencesRow
            >,
          ),
          WorldPreferencesRow,
          PrefetchHooks Function()
        > {
  $$WorldPreferencesTableTableManager(
    _$AppDatabase db,
    $WorldPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorldPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorldPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorldPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> hemisphere = const Value.absent(),
              }) => WorldPreferencesCompanion(id: id, hemisphere: hemisphere),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> hemisphere = const Value.absent(),
              }) => WorldPreferencesCompanion.insert(
                id: id,
                hemisphere: hemisphere,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorldPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorldPreferencesTable,
      WorldPreferencesRow,
      $$WorldPreferencesTableFilterComposer,
      $$WorldPreferencesTableOrderingComposer,
      $$WorldPreferencesTableAnnotationComposer,
      $$WorldPreferencesTableCreateCompanionBuilder,
      $$WorldPreferencesTableUpdateCompanionBuilder,
      (
        WorldPreferencesRow,
        BaseReferences<
          _$AppDatabase,
          $WorldPreferencesTable,
          WorldPreferencesRow
        >,
      ),
      WorldPreferencesRow,
      PrefetchHooks Function()
    >;
typedef $$WeatherDaysTableCreateCompanionBuilder =
    WeatherDaysCompanion Function({
      Value<int> dayNumber,
      required String season,
      required String morning,
      Value<String?> afternoon,
      Value<int?> changeMinute,
    });
typedef $$WeatherDaysTableUpdateCompanionBuilder =
    WeatherDaysCompanion Function({
      Value<int> dayNumber,
      Value<String> season,
      Value<String> morning,
      Value<String?> afternoon,
      Value<int?> changeMinute,
    });

class $$WeatherDaysTableFilterComposer
    extends Composer<_$AppDatabase, $WeatherDaysTable> {
  $$WeatherDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get dayNumber => $composableBuilder(
    column: $table.dayNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get morning => $composableBuilder(
    column: $table.morning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get afternoon => $composableBuilder(
    column: $table.afternoon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changeMinute => $composableBuilder(
    column: $table.changeMinute,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeatherDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $WeatherDaysTable> {
  $$WeatherDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get dayNumber => $composableBuilder(
    column: $table.dayNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get morning => $composableBuilder(
    column: $table.morning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afternoon => $composableBuilder(
    column: $table.afternoon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changeMinute => $composableBuilder(
    column: $table.changeMinute,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeatherDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeatherDaysTable> {
  $$WeatherDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get dayNumber =>
      $composableBuilder(column: $table.dayNumber, builder: (column) => column);

  GeneratedColumn<String> get season =>
      $composableBuilder(column: $table.season, builder: (column) => column);

  GeneratedColumn<String> get morning =>
      $composableBuilder(column: $table.morning, builder: (column) => column);

  GeneratedColumn<String> get afternoon =>
      $composableBuilder(column: $table.afternoon, builder: (column) => column);

  GeneratedColumn<int> get changeMinute => $composableBuilder(
    column: $table.changeMinute,
    builder: (column) => column,
  );
}

class $$WeatherDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeatherDaysTable,
          WeatherDayRow,
          $$WeatherDaysTableFilterComposer,
          $$WeatherDaysTableOrderingComposer,
          $$WeatherDaysTableAnnotationComposer,
          $$WeatherDaysTableCreateCompanionBuilder,
          $$WeatherDaysTableUpdateCompanionBuilder,
          (
            WeatherDayRow,
            BaseReferences<_$AppDatabase, $WeatherDaysTable, WeatherDayRow>,
          ),
          WeatherDayRow,
          PrefetchHooks Function()
        > {
  $$WeatherDaysTableTableManager(_$AppDatabase db, $WeatherDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeatherDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeatherDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeatherDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> dayNumber = const Value.absent(),
                Value<String> season = const Value.absent(),
                Value<String> morning = const Value.absent(),
                Value<String?> afternoon = const Value.absent(),
                Value<int?> changeMinute = const Value.absent(),
              }) => WeatherDaysCompanion(
                dayNumber: dayNumber,
                season: season,
                morning: morning,
                afternoon: afternoon,
                changeMinute: changeMinute,
              ),
          createCompanionCallback:
              ({
                Value<int> dayNumber = const Value.absent(),
                required String season,
                required String morning,
                Value<String?> afternoon = const Value.absent(),
                Value<int?> changeMinute = const Value.absent(),
              }) => WeatherDaysCompanion.insert(
                dayNumber: dayNumber,
                season: season,
                morning: morning,
                afternoon: afternoon,
                changeMinute: changeMinute,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeatherDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeatherDaysTable,
      WeatherDayRow,
      $$WeatherDaysTableFilterComposer,
      $$WeatherDaysTableOrderingComposer,
      $$WeatherDaysTableAnnotationComposer,
      $$WeatherDaysTableCreateCompanionBuilder,
      $$WeatherDaysTableUpdateCompanionBuilder,
      (
        WeatherDayRow,
        BaseReferences<_$AppDatabase, $WeatherDaysTable, WeatherDayRow>,
      ),
      WeatherDayRow,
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
  $$GameSaveTableTableManager get gameSave =>
      $$GameSaveTableTableManager(_db, _db.gameSave);
  $$WorldPreferencesTableTableManager get worldPreferences =>
      $$WorldPreferencesTableTableManager(_db, _db.worldPreferences);
  $$WeatherDaysTableTableManager get weatherDays =>
      $$WeatherDaysTableTableManager(_db, _db.weatherDays);
}
