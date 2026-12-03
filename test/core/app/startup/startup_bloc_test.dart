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
import 'package:querencia/features/design_data/domain/entities/design_data_failure.dart';
import 'package:querencia/features/design_data/domain/entities/design_data_issue.dart';
import 'package:querencia/features/design_data/domain/usecases/validate_design_data.dart';
import 'package:querencia/features/session/domain/usecases/open_session.dart';

import '../../../support/fake_app_logger.dart';

class _MockDatabaseOpener extends Mock implements DatabaseOpener {}

class _MockOpenSession extends Mock implements OpenSession {}

class _MockValidateDesignData extends Mock implements ValidateDesignData {}

void main() {
  late _MockDatabaseOpener opener;
  late _MockOpenSession openSession;
  late _MockValidateDesignData validate;
  late FakeAppLogger logger;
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
    validate = _MockValidateDesignData();
    logger = FakeAppLogger();
    database = AppDatabase(NativeDatabase.memory());
    calls = [];

    when(() => opener.open()).thenAnswer((_) async {
      calls.add('open');
      return right(database);
    });
    when(() => validate(any())).thenAnswer((_) async {
      calls.add('validate');
      return right(unit);
    });
    when(() => openSession(any())).thenAnswer((_) async {
      calls.add('openSession');
      return right(catchUp);
    });
  });

  tearDown(() => database.close());

  StartupBloc bloc({List<Future<void> Function()> steps = const []}) =>
      StartupBloc(
        afterDatabaseOpen: steps,
        databaseOpener: opener,
        validateDesignData: validate,
        logger: logger,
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
      'opens the database, validates the design data and only then builds '
      'the session use case',
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      verify: (_) => expect(calls, [
        'open',
        'validate',
        'createOpenSession',
        'openSession',
      ]),
    );

    blocTest<StartupBloc, StartupState>(
      'the first opening has nothing to catch up with',
      setUp: () => when(() => openSession(any())).thenAnswer(
        (_) async => right(CatchUp.none),
      ),
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      expect: () => [const StartupReady(CatchUp.none)],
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
        verifyNever(() => validate(any()));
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

  group('when the design data is not valid', () {
    const failure = DesignDataFailure([
      DesignDataIssue(
        file: 'animals.json',
        path: 'items[0].lifespanDays',
        reason: 'is required',
      ),
      DesignDataIssue(
        file: 'time_rules.json',
        path: 'stepMinutes',
        reason: 'must be at least 1 but is 0',
      ),
    ]);

    blocTest<StartupBloc, StartupState>(
      'fails with every issue and the session is never opened',
      setUp: () =>
          when(() => validate(any())).thenAnswer((_) async => left(failure)),
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      expect: () => [const StartupFailed(failure)],
      verify: (_) {
        verifyNever(() => openSession(any()));
        expect(calls, isNot(contains('createOpenSession')));
      },
    );

    blocTest<StartupBloc, StartupState>(
      'the error is logged with the files, fields and reasons',
      setUp: () =>
          when(() => validate(any())).thenAnswer((_) async => left(failure)),
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      verify: (_) {
        expect(logger.errors, hasLength(1));
        final message = logger.errors.single.message;
        expect(message, contains('animals.json'));
        expect(message, contains('items[0].lifespanDays'));
        expect(message, contains('time_rules.json'));
        expect(message, contains('must be at least 1 but is 0'));
      },
    );

    blocTest<StartupBloc, StartupState>(
      'valid data logs nothing',
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      verify: (_) => expect(logger.calls, isEmpty),
    );

    blocTest<StartupBloc, StartupState>(
      'a design data file that cannot be read fails with that failure '
      '(already logged by the repository, not logged again)',
      setUp: () => when(() => validate(any())).thenAnswer(
        (_) async => left(const StorageFailure('cannot read data')),
      ),
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      expect: () => [const StartupFailed(StorageFailure('cannot read data'))],
      verify: (_) {
        verifyNever(() => openSession(any()));
        expect(logger.calls, isEmpty);
      },
    );
  });

  group('the steps of a flavor after the database is open', () {
    blocTest<StartupBloc, StartupState>(
      'run in order, after opening the database and before validating',
      build: () => bloc(
        steps: [
          () async => calls.add('step 1'),
          () async => calls.add('step 2'),
        ],
      ),
      act: (b) => b.add(const StartupRequested()),
      verify: (_) => expect(calls, [
        'open',
        'step 1',
        'step 2',
        'validate',
        'createOpenSession',
        'openSession',
      ]),
    );

    blocTest<StartupBloc, StartupState>(
      'a step that fails is logged and the game still starts',
      build: () => bloc(
        steps: [
          () async => throw Exception('dev tools broke'),
          () async => calls.add('step 2'),
        ],
      ),
      act: (b) => b.add(const StartupRequested()),
      expect: () => [StartupReady(catchUp)],
      verify: (_) {
        expect(logger.errors, hasLength(1));
        expect(logger.errors.single.message, contains('startup step'));
        expect(calls, contains('step 2'));
      },
    );

    blocTest<StartupBloc, StartupState>(
      'do not run if the database cannot be opened',
      setUp: () => when(() => opener.open()).thenAnswer(
        (_) async => left(const StorageFailure('cannot open')),
      ),
      build: () => bloc(steps: [() async => calls.add('step')]),
      act: (b) => b.add(const StartupRequested()),
      verify: (_) => expect(calls, isNot(contains('step'))),
    );

    blocTest<StartupBloc, StartupState>(
      'there are none by default',
      build: bloc,
      act: (b) => b.add(const StartupRequested()),
      verify: (_) => expect(logger.calls, isEmpty),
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
          validateDesignData: validate,
          logger: FakeAppLogger(),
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
        validateDesignData: validate,
        logger: FakeAppLogger(),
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
