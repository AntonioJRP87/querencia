import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';

import '../../../support/fake_app_logger.dart';

void main() {
  late AppDatabase db;
  late FakeAppLogger logger;
  late SettingsRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    logger = FakeAppLogger();
    repository = SettingsRepositoryImpl(database: db, logger: logger);
  });

  tearDown(() => db.close());

  Future<AppLanguage?> language() async =>
      (await repository.getLanguage()).getRight().toNullable();

  test('there is no choice on an empty database', () async {
    expect(
      await repository.getLanguage(),
      right<Failure, AppLanguage?>(null),
    );
  });

  for (final chosen in AppLanguage.values) {
    test('saves and reads back ${chosen.code}', () async {
      expect(await repository.saveLanguage(chosen), right<Failure, Unit>(unit));

      expect(await language(), chosen);
    });
  }

  test('stores the language code', () async {
    await repository.saveLanguage(AppLanguage.en);

    final row = await db.select(db.appPreferences).getSingle();
    expect(row.languageCode, 'en');
  });

  test('changing the choice keeps a single row', () async {
    await repository.saveLanguage(AppLanguage.es);
    await repository.saveLanguage(AppLanguage.en);
    await repository.saveLanguage(AppLanguage.es);

    expect(await db.select(db.appPreferences).get(), hasLength(1));
    expect(await language(), AppLanguage.es);
  });

  test('a code it does not know counts as no choice', () async {
    await db
        .into(db.appPreferences)
        .insert(
          AppPreferencesCompanion.insert(languageCode: const Value('fr')),
        );

    expect(await language(), isNull);
    expect(logger.calls, isEmpty);
  });

  test('a row without a language counts as no choice', () async {
    await db.into(db.appPreferences).insert(const AppPreferencesCompanion());

    expect(await language(), isNull);
  });

  test('logs nothing when it works', () async {
    await repository.saveLanguage(AppLanguage.es);
    await language();

    expect(logger.calls, isEmpty);
  });

  group('when the database fails', () {
    setUp(() => db.customStatement('drop table app_preferences'));

    test('reading returns a storage failure and logs it', () async {
      final result = await repository.getLanguage();

      expect(result.getLeft().toNullable(), isA<StorageFailure>());
      expect(logger.errors, hasLength(1));
    });

    test('saving returns a storage failure and logs it', () async {
      final result = await repository.saveLanguage(AppLanguage.es);

      expect(result.getLeft().toNullable(), isA<StorageFailure>());
      expect(logger.errors, hasLength(1));
    });
  });
}
