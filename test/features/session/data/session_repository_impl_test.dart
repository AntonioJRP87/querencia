import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/session/data/repositories/session_repository_impl.dart';
import 'package:querencia/features/session/domain/entities/dev_time_state.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';

import '../../../support/fake_app_logger.dart';

void main() {
  late AppDatabase db;
  late FakeAppLogger logger;
  late SessionRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    logger = FakeAppLogger();
    repository = SessionRepositoryImpl(database: db, logger: logger);
  });

  tearDown(() => db.close());

  Future<SessionSnapshot> snapshot() async =>
      (await repository.getSnapshot()).getRight().toNullable()!;

  group('getSnapshot', () {
    test('on an empty database: never played, no saved game', () async {
      expect(await snapshot(), const SessionSnapshot.empty());
    });

    test('has a saved game when the game creation time is filled in', () async {
      await db
          .into(db.sessionState)
          .insert(
            SessionStateCompanion.insert(gameCreatedAt: const Value(5000)),
          );

      final result = await snapshot();

      expect(result.hasSavedGame, isTrue);
      expect(result.lastPlayedAt, isNull);
    });

    test('reads the last played time back as local time', () async {
      final played = DateTime.utc(2026, 3, 10, 12, 30);
      await db
          .into(db.sessionState)
          .insert(
            SessionStateCompanion.insert(
              lastPlayedAt: Value(played.millisecondsSinceEpoch),
            ),
          );

      final result = await snapshot();

      expect(result.lastPlayedAt!.isUtc, isFalse);
      expect(result.lastPlayedAt!.isAtSameMomentAs(played), isTrue);
    });
  });

  group('saveLastPlayedAt', () {
    test('saves and reads back the same moment', () async {
      final time = DateTime(2026, 3, 10, 12, 30, 15, 250);

      expect(
        await repository.saveLastPlayedAt(time),
        right<Failure, Unit>(unit),
      );

      expect((await snapshot()).lastPlayedAt, time);
    });

    test(
      'stores UTC milliseconds, whatever the time zone of the value',
      () async {
        final utc = DateTime.utc(2026, 3, 10, 12);

        await repository.saveLastPlayedAt(utc);
        await repository.saveLastPlayedAt(utc.toLocal());

        final row = await db.select(db.sessionState).getSingle();
        expect(row.lastPlayedAt, utc.millisecondsSinceEpoch);
      },
    );

    test('a second save updates the same single row', () async {
      await repository.saveLastPlayedAt(DateTime(2026, 3, 10, 12));
      await repository.saveLastPlayedAt(DateTime(2026, 3, 11, 9));

      final rows = await db.select(db.sessionState).get();
      expect(rows, hasLength(1));
      expect((await snapshot()).lastPlayedAt, DateTime(2026, 3, 11, 9));
    });

    test('keeps the saved game when the time is updated', () async {
      await db
          .into(db.sessionState)
          .insert(
            SessionStateCompanion.insert(gameCreatedAt: const Value(5000)),
          );

      await repository.saveLastPlayedAt(DateTime(2026, 3, 10, 12));

      final result = await snapshot();
      expect(result.hasSavedGame, isTrue);
      expect(result.lastPlayedAt, DateTime(2026, 3, 10, 12));
      final row = await db.select(db.sessionState).getSingle();
      expect(row.gameCreatedAt, 5000);
    });

    test('logs nothing when it works', () async {
      await repository.saveLastPlayedAt(DateTime(2026, 3, 10, 12));
      await snapshot();

      expect(logger.calls, isEmpty);
    });
  });

  group('dev time state', () {
    test('is normal time when nothing was saved', () async {
      expect(
        await repository.getDevTimeState(),
        right<Failure, DevTimeState>(const DevTimeState.normal()),
      );
    });

    test('saves and reads back the speed and the offset', () async {
      const state = DevTimeState(speed: 1440, offset: Duration(days: 3));

      expect(
        await repository.saveDevTimeState(state),
        right<Failure, Unit>(unit),
      );

      expect(
        await repository.getDevTimeState(),
        right<Failure, DevTimeState>(state),
      );
    });

    test('keeps an offset that is not a whole number of days', () async {
      const state = DevTimeState(
        speed: 60,
        offset: Duration(hours: 5, minutes: 7, seconds: 3, milliseconds: 250),
      );

      await repository.saveDevTimeState(state);

      expect(
        (await repository.getDevTimeState()).getRight().toNullable(),
        state,
      );
    });

    test('a second save updates the same single row', () async {
      await repository.saveDevTimeState(
        const DevTimeState(speed: 60, offset: Duration(days: 1)),
      );
      await repository.saveDevTimeState(const DevTimeState.normal());

      expect(await db.select(db.devTimeState).get(), hasLength(1));
      expect(
        await repository.getDevTimeState(),
        right<Failure, DevTimeState>(const DevTimeState.normal()),
      );
    });

    test('is separate from the session state', () async {
      await repository.saveDevTimeState(
        const DevTimeState(speed: 60, offset: Duration.zero),
      );

      expect(await snapshot(), const SessionSnapshot.empty());
      expect(await db.select(db.sessionState).get(), isEmpty);
    });
  });

  group('when the database fails', () {
    setUp(() async {
      await db.customStatement('drop table session_state');
      await db.customStatement('drop table dev_time_state');
    });

    test('getSnapshot returns a storage failure and logs it', () async {
      final result = await repository.getSnapshot();

      expect(result.getLeft().toNullable(), isA<StorageFailure>());
      expect(logger.errors, hasLength(1));
    });

    test('saveLastPlayedAt returns a storage failure and logs it', () async {
      final result = await repository.saveLastPlayedAt(DateTime(2026));

      expect(result.getLeft().toNullable(), isA<StorageFailure>());
      expect(logger.errors, hasLength(1));
    });

    test('the dev time state methods return a storage failure', () async {
      final read = await repository.getDevTimeState();
      final write = await repository.saveDevTimeState(
        const DevTimeState.normal(),
      );

      expect(read.getLeft().toNullable(), isA<StorageFailure>());
      expect(write.getLeft().toNullable(), isA<StorageFailure>());
      expect(logger.errors, hasLength(2));
    });
  });
}
