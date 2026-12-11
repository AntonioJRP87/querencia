import 'dart:io';

import 'package:drift/drift.dart' hide DatabaseOpener, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/database/database_opener.dart';
import 'package:querencia/core/errors/failure.dart';

import '../../support/fake_app_logger.dart';

void main() {
  late Directory folder;
  late FakeAppLogger logger;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('querencia_db_');
    logger = FakeAppLogger();
  });

  tearDown(() {
    if (folder.existsSync()) folder.deleteSync(recursive: true);
  });

  DatabaseOpener openerFor(Directory directory) => DatabaseOpener(
    directory: () async => directory,
    logger: logger,
  );

  File databaseFile() => File('${folder.path}/querencia.sqlite');

  /// Names of everything in the folder, to see nothing is added or removed.
  List<String> listing() =>
      folder.listSync().map((e) => e.uri.pathSegments.last).toList()..sort();

  /// A real database with one saved session, closed, at [file].
  Future<void> createDatabase(File file, {int? userVersion}) async {
    final db = AppDatabase(NativeDatabase(file));
    await db
        .into(db.sessionState)
        .insert(
          SessionStateCompanion.insert(lastPlayedAt: const Value(123456)),
        );
    if (userVersion != null) {
      await db.customStatement('pragma user_version = $userVersion');
    }
    await db.close();
  }

  Future<void> closeIfOpen(Either<Failure, AppDatabase> result) async {
    await result.match((_) async {}, (db) => db.close());
  }

  group('a new folder', () {
    test('creates an empty database', () async {
      final result = await openerFor(folder).open();
      addTearDown(() => closeIfOpen(result));

      expect(result.isRight(), isTrue);
      expect(databaseFile().existsSync(), isTrue);

      final db = result.getRight().toNullable()!;
      expect(await db.select(db.sessionState).get(), isEmpty);
      final version = await db.customSelect('pragma user_version').getSingle();
      expect(version.read<int>('user_version'), 2);
    });

    test('logs nothing', () async {
      final result = await openerFor(folder).open();
      addTearDown(() => closeIfOpen(result));

      expect(logger.calls, isEmpty);
    });
  });

  group('an existing database', () {
    test('is reopened with its data intact', () async {
      await createDatabase(databaseFile());

      final result = await openerFor(folder).open();
      addTearDown(() => closeIfOpen(result));

      expect(result.isRight(), isTrue);
      final db = result.getRight().toNullable()!;
      final row = await db.select(db.sessionState).getSingle();
      expect(row.lastPlayedAt, 123456);
    });

    test('opening twice gives the same database', () async {
      final opener = openerFor(folder);

      final first = await opener.open();
      final second = await opener.open();
      addTearDown(() => closeIfOpen(first));

      expect(second.getRight().toNullable(), first.getRight().toNullable());
      expect(opener.database, first.getRight().toNullable());
    });
  });

  group('a database that cannot be read', () {
    Future<void> writeGarbage(File file) => file.writeAsBytes(
      Uint8List.fromList(List<int>.generate(500, (i) => (i * 7 + 3) % 256)),
    );

    test('gives a storage failure', () async {
      await writeGarbage(databaseFile());

      final result = await openerFor(folder).open();

      expect(result.getLeft().toNullable(), isA<StorageFailure>());
    });

    test('leaves the file with exactly the same bytes', () async {
      await writeGarbage(databaseFile());
      final before = await databaseFile().readAsBytes();

      await openerFor(folder).open();

      expect(await databaseFile().readAsBytes(), before);
    });

    test('creates no new database and no extra files', () async {
      await writeGarbage(databaseFile());
      final before = listing();

      await openerFor(folder).open();

      expect(listing(), before);
      expect(before, ['querencia.sqlite']);
    });

    test('is not deleted or renamed', () async {
      await writeGarbage(databaseFile());

      await openerFor(folder).open();

      expect(databaseFile().existsSync(), isTrue);
    });

    test('logs the error once', () async {
      await writeGarbage(databaseFile());

      await openerFor(folder).open();

      expect(logger.errors, hasLength(1));
      expect(logger.errors.single.error, isNotNull);
    });

    test('a truncated real database is not repaired either', () async {
      await createDatabase(databaseFile());
      final bytes = await databaseFile().readAsBytes();
      await databaseFile().writeAsBytes(bytes.sublist(0, 150));
      final before = await databaseFile().readAsBytes();

      final result = await openerFor(folder).open();

      expect(result.isLeft(), isTrue);
      expect(await databaseFile().readAsBytes(), before);
    });

    test('can be tried again once the file is fixed', () async {
      await writeGarbage(databaseFile());
      final opener = openerFor(folder);
      expect((await opener.open()).isLeft(), isTrue);

      await databaseFile().delete();
      final retry = await opener.open();
      addTearDown(() => closeIfOpen(retry));

      expect(retry.isRight(), isTrue);
    });
  });

  group('a database from a newer version of the game', () {
    test('gives a migration failure', () async {
      await createDatabase(databaseFile(), userVersion: 99);

      final result = await openerFor(folder).open();

      expect(result.getLeft().toNullable(), isA<MigrationFailure>());
    });

    test('is left untouched, with its data and its version', () async {
      await createDatabase(databaseFile(), userVersion: 99);
      final before = await databaseFile().readAsBytes();
      final listingBefore = listing();

      await openerFor(folder).open();

      expect(await databaseFile().readAsBytes(), before);
      expect(listing(), listingBefore);
    });

    test('logs the error once', () async {
      await createDatabase(databaseFile(), userVersion: 99);

      await openerFor(folder).open();

      expect(logger.errors, hasLength(1));
    });
  });

  group('a folder that cannot be used', () {
    test('creates a missing folder, as Drift does', () async {
      final missing = Directory('${folder.path}/does/not/exist');

      final result = await openerFor(missing).open();
      addTearDown(() => closeIfOpen(result));

      expect(result.isRight(), isTrue);
      expect(File('${missing.path}/querencia.sqlite').existsSync(), isTrue);
    });

    test('gives a storage failure when the folder cannot be created', () async {
      // A regular file is in the way, so no folder can exist below it.
      final blocker = File('${folder.path}/blocker')..writeAsStringSync('x');
      final blocked = Directory('${blocker.path}/data');

      final result = await openerFor(blocked).open();

      expect(result.getLeft().toNullable(), isA<StorageFailure>());
      expect(logger.errors, hasLength(1));
      expect(blocker.readAsStringSync(), 'x');
    });

    test('gives a storage failure when the folder cannot be found', () async {
      final opener = DatabaseOpener(
        directory: () async => throw const FileSystemException('no folder'),
        logger: logger,
      );

      final result = await opener.open();

      expect(result.getLeft().toNullable(), isA<StorageFailure>());
    });
  });

  test('database cannot be used before opening', () {
    expect(() => openerFor(folder).database, throwsStateError);
  });
}
