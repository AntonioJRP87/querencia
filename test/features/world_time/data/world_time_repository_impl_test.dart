import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/world_time/data/datasources/world_time_rules_source.dart';
import 'package:querencia/features/world_time/data/repositories/world_time_repository_impl.dart';
import 'package:querencia/features/world_time/domain/entities/game_save.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/domain/entities/weather_day.dart';

import '../../../support/fake_app_logger.dart';
import '../../../support/fake_asset_bundle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeAppLogger logger;
  late WorldTimeRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    logger = FakeAppLogger();
    repository = WorldTimeRepositoryImpl(
      database: () => db,
      logger: logger,
      rulesSource: WorldTimeRulesSource(
        bundle: FakeAssetBundle({
          WorldTimeRulesSource.assetPath: File(
            WorldTimeRulesSource.assetPath,
          ).readAsStringSync(),
        }),
      ),
    );
  });

  tearDown(() => db.close());

  T rightOf<T>(Either<Failure, T> result) => result.match(
    (failure) => fail('Expected a value, got $failure'),
    (value) => value,
  );

  void expectStorageFailure(Either<Failure, Object?> result) {
    expect(result.getLeft().toNullable(), isA<StorageFailure>());
    expect(logger.errors, hasLength(1));
  }

  group('rules', () {
    test('come from world_time.json, with its problems', () async {
      final read = await repository.loadRules();
      expect(read.issues, isEmpty);
      expect(read.rules.weather.changeFromMinute, 600);
    });
  });

  group('the game save (RF-19)', () {
    final created = DateTime(2027, 1, 5, 9, 30, 15, 250);

    test('there is none in an empty database', () async {
      expect(rightOf(await repository.getGameSave()), isNull);
    });

    test('is created with id 1 and read back, the date in UTC ms', () async {
      final saved = rightOf(
        await repository.createGameSave(
          GameSave(seed: 0xFFFFFFFF, createdAt: created),
        ),
      );
      expect(saved.seed, 0xFFFFFFFF);
      expect(saved.createdAt.isAtSameMomentAs(created), isTrue);

      final row = await db.select(db.gameSave).getSingle();
      expect(row.id, 1);
      expect(row.createdAt, created.toUtc().millisecondsSinceEpoch);

      final read = rightOf(await repository.getGameSave())!;
      expect(read.seed, 0xFFFFFFFF);
      expect(read.createdAt.isUtc, isFalse);
      expect(read.createdAt.isAtSameMomentAs(created), isTrue);
    });

    test('creating it again keeps the first one', () async {
      await repository.createGameSave(GameSave(seed: 1, createdAt: created));
      final again = rightOf(
        await repository.createGameSave(
          GameSave(seed: 2, createdAt: created.add(const Duration(days: 3))),
        ),
      );
      expect(again.seed, 1);
      expect(again.createdAt.isAtSameMomentAs(created), isTrue);
      expect(await db.select(db.gameSave).get(), hasLength(1));
    });

    test('a broken table gives a storage failure', () async {
      await db.customStatement('drop table game_save');
      expectStorageFailure(await repository.getGameSave());
    });

    test('a broken table cannot create it', () async {
      await db.customStatement('drop table game_save');
      expectStorageFailure(
        await repository.createGameSave(GameSave(seed: 1, createdAt: created)),
      );
    });
  });

  group('the hemisphere preference (RF-4, RF-9)', () {
    test('is automatic in an empty database', () async {
      expect(
        rightOf(await repository.getHemispherePreference()),
        HemispherePreference.automatic,
      );
    });

    test('saves north, south and automatic (null)', () async {
      for (final preference in [
        HemispherePreference.south,
        HemispherePreference.north,
        HemispherePreference.automatic,
      ]) {
        expect(
          await repository.saveHemispherePreference(preference),
          right<Failure, Unit>(unit),
        );
        expect(rightOf(await repository.getHemispherePreference()), preference);
      }
      final row = await db.select(db.worldPreferences).getSingle();
      expect(row.id, 1);
      expect(row.hemisphere, isNull);
    });

    test('is stored as north or south', () async {
      await repository.saveHemispherePreference(HemispherePreference.south);
      final row = await db.select(db.worldPreferences).getSingle();
      expect(row.hemisphere, 'south');
    });

    test('an unknown value is a failure', () async {
      await db
          .into(db.worldPreferences)
          .insert(
            const WorldPreferencesCompanion(
              id: Value(1),
              hemisphere: Value('east'),
            ),
          );
      expectStorageFailure(await repository.getHemispherePreference());
    });

    test('a broken table gives a storage failure', () async {
      await db.customStatement('drop table world_preferences');
      expectStorageFailure(await repository.getHemispherePreference());
    });

    test('a broken table cannot save it', () async {
      await db.customStatement('drop table world_preferences');
      expectStorageFailure(
        await repository.saveHemispherePreference(HemispherePreference.north),
      );
    });
  });

  group('the resolved weather days (RF-24, RF-25)', () {
    const date = LocalDate(2027, 4, 2);
    final changing = WeatherDay(
      date: date,
      season: Season.spring,
      morning: Weather.sunny,
      afternoon: Weather.storm,
      changeMinute: 845,
    );

    test('a day that is not resolved is null', () async {
      expect(rightOf(await repository.getWeatherDay(date)), isNull);
    });

    test('a day is saved by its number and read back as it was', () async {
      final quiet = WeatherDay(
        date: date.next,
        season: Season.spring,
        morning: Weather.fog,
      );
      expect(rightOf(await repository.saveWeatherDay(changing)), changing);
      expect(rightOf(await repository.saveWeatherDay(quiet)), quiet);

      expect(rightOf(await repository.getWeatherDay(date)), changing);
      expect(rightOf(await repository.getWeatherDay(date.next)), quiet);
      final rows = await db.select(db.weatherDays).get();
      expect(rows.map((row) => row.dayNumber), contains(date.dayNumber));
    });

    test('a resolved day is never worked out again: saving another weather '
        'for it keeps the first', () async {
      await repository.saveWeatherDay(changing);
      final other = WeatherDay(
        date: date,
        season: Season.summer,
        morning: Weather.snow,
      );
      expect(rightOf(await repository.saveWeatherDay(other)), changing);
      expect(rightOf(await repository.getWeatherDay(date)), changing);
    });

    test('pruning removes the days before the first one kept', () async {
      const today = LocalDate(2027, 6, 30);
      for (var back = 0; back <= 62; back++) {
        await repository.saveWeatherDay(
          WeatherDay(
            date: LocalDate.fromDayNumber(today.dayNumber - back),
            season: Season.summer,
            morning: Weather.sunny,
          ),
        );
      }
      final firstKept = LocalDate.fromDayNumber(today.dayNumber - 60);

      expect(rightOf(await repository.pruneWeatherDaysBefore(firstKept)), 2);

      final left = await db.select(db.weatherDays).get();
      expect(left, hasLength(61));
      expect(rightOf(await repository.getWeatherDay(firstKept)), isNotNull);
      expect(
        rightOf(await repository.getWeatherDay(firstKept.previous)),
        isNull,
      );
    });

    test('a stored weather that is unknown is a failure', () async {
      await db
          .into(db.weatherDays)
          .insert(
            WeatherDaysCompanion.insert(
              dayNumber: Value(date.dayNumber),
              season: 'spring',
              morning: 'hail',
            ),
          );
      expectStorageFailure(await repository.getWeatherDay(date));
    });

    test('a broken table gives storage failures', () async {
      await db.customStatement('drop table weather_days');
      expectStorageFailure(await repository.getWeatherDay(date));
      logger.calls.clear();
      expectStorageFailure(await repository.saveWeatherDay(changing));
      logger.calls.clear();
      expectStorageFailure(await repository.pruneWeatherDaysBefore(date));
    });
  });
}
