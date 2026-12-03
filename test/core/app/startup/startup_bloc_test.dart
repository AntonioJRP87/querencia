import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/app/startup/startup_bloc.dart';
import 'package:querencia/core/database/app_database.dart';
import 'package:querencia/core/database/database_opener.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/catch_up.dart';
import 'package:querencia/features/session/domain/usecases/open_session.dart';

import '../../../support/fake_app_logger.dart';

class _MockDatabaseOpener extends Mock implements DatabaseOpener {}

class _MockOpenSession extends Mock implements OpenSession {}

void main() {
  late _MockDatabaseOpener opener;
  late _MockOpenSession openSession;
  late AppDatabase database;
  late List<String> calls;

  final catchUp = CatchUp(
    previousLastPlayedAt: DateTime(2026, 3, 10, 12),
    elapsed: const Duration(hours: 2),
    steps: 8,
    wasCapped: false,
    clockWentBack: false,
  );

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    opener = _MockDatabaseOpener();
    openSession = _MockOpenSession();
    database = AppDatabase(NativeDatabase.memory());
    calls = [];

    when(() => opener.open()).thenAnswer((_) async {
      calls.add('open');
      return right(database);
    });
    when(() => openSession(any())).thenAnswer((_) async {
      calls.add('openSession');
      return right(catchUp);
    });
  });

  tearDown(() => database.close());

  StartupBloc bloc() => StartupBloc(
    databaseOpener: opener,
    createOpenSession: () {
      calls.add('createOpenSession');
      return openSession;
    },
  );

  test('starts in progress', () {
    expect(bloc().state, const StartupInProgress());
  });

  group('when everything works', () {
    blocTest<StartupBloc, StartupState>(
      'is ready with what there is to catch up with',
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      expect: () => [StartupReady(catchUp)],
    );

    blocTest<StartupBloc, StartupState>(
      'opens the database first and only then builds the session use case',
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      verify: (_) =>
          expect(calls, ['open', 'createOpenSession', 'openSession']),
    );

    blocTest<StartupBloc, StartupState>(
      'the first opening has nothing to catch up with',
      setUp: () => when(() => openSession(any())).thenAnswer(
        (_) async => right(const CatchUp.none()),
      ),
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      expect: () => [const StartupReady(CatchUp.none())],
    );
  });

  group('when the database cannot be opened', () {
    blocTest<StartupBloc, StartupState>(
      'an unreadable database fails and the game does not go on',
      setUp: () => when(() => opener.open()).thenAnswer(
        (_) async => left(const StorageFailure('cannot open')),
      ),
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      expect: () => [const StartupFailed(StorageFailure('cannot open'))],
      verify: (_) {
        verifyNever(() => openSession(any()));
        expect(calls, isNot(contains('createOpenSession')));
      },
    );

    blocTest<StartupBloc, StartupState>(
      'a database from a newer version fails with a migration failure',
      setUp: () => when(() => opener.open()).thenAnswer(
        (_) async => left(const MigrationFailure('newer database')),
      ),
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      expect: () => [const StartupFailed(MigrationFailure('newer database'))],
      verify: (_) => verifyNever(() => openSession(any())),
    );
  });

  group('when opening the session fails', () {
    blocTest<StartupBloc, StartupState>(
      'fails with the failure of the use case',
      setUp: () => when(() => openSession(any())).thenAnswer(
        (_) async => left(const StorageFailure('cannot save')),
      ),
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      expect: () => [const StartupFailed(StorageFailure('cannot save'))],
    );
  });

  group('trying again', () {
    blocTest<StartupBloc, StartupState>(
      'goes through progress again and can end ready',
      setUp: () {
        var attempts = 0;
        when(() => opener.open()).thenAnswer((_) async {
          attempts++;
          return attempts == 1
              ? left(const StorageFailure('cannot open'))
              : right(database);
        });
      },
      build: bloc,
      act: (b) async {
        b.add(const StartupRequested());
        await Future<void>.delayed(Duration.zero);
        b.add(const StartupRequested());
      },
      expect: () => [
        const StartupFailed(StorageFailure('cannot open')),
        const StartupInProgress(),
        StartupReady(catchUp),
      ],
    );
  });

  group('with the real database opener and a corrupt file', () {
    late Directory folder;
    late File file;

    setUp(() {
      folder = Directory.systemTemp.createTempSync('querencia_startup_');
      file = File('${folder.path}/querencia.sqlite')
        ..writeAsBytesSync(List<int>.generate(500, (i) => (i * 13 + 5) % 256));
    });

    tearDown(() => folder.deleteSync(recursive: true));

    blocTest<StartupBloc, StartupState>(
      'fails, never opens the session and leaves the file as it was',
      build: () {
        final real = DatabaseOpener(
          directory: () async => folder,
          logger: FakeAppLogger(),
        );
        return StartupBloc(
          databaseOpener: real,
          createOpenSession: () => openSession,
        );
      },
      act: (b) => b.add(const StartupRequested()),
      verify: (b) {
        expect(b.state, isA<StartupFailed>());
        expect((b.state as StartupFailed).failure, isA<StorageFailure>());
        verifyNever(() => openSession(any()));
      },
      expect: () => [isA<StartupFailed>()],
    );

    test('the bytes of the file are identical afterwards', () async {
      final before = file.readAsBytesSync();
      final real = DatabaseOpener(
        directory: () async => folder,
        logger: FakeAppLogger(),
      );
      final startup = StartupBloc(
        databaseOpener: real,
        createOpenSession: () => openSession,
      )..add(const StartupRequested());
      await startup.stream.firstWhere((s) => s is! StartupInProgress);
      await startup.close();

      expect(file.readAsBytesSync(), before);
      expect(folder.listSync(), hasLength(1));
    });
  });

  group('states', () {
    test('compare by value', () {
      expect(const StartupInProgress(), const StartupInProgress());
      expect(StartupReady(catchUp), StartupReady(catchUp));
      expect(
        const StartupFailed(StorageFailure('a')),
        const StartupFailed(StorageFailure('a')),
      );
      expect(
        const StartupFailed(StorageFailure('a')),
        isNot(const StartupFailed(MigrationFailure('a'))),
      );
    });
  });
}
