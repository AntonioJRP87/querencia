import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/errors/use_case.dart';
import 'package:querencia/core/time/time_rules.dart';
import 'package:querencia/features/session/domain/entities/dev_time_state.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';
import 'package:querencia/features/session/domain/repositories/session_repository.dart';
import 'package:querencia/features/session/domain/usecases/save_last_played.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';

import '../../../../support/fake_app_logger.dart';
import '../../../../support/fake_game_clock.dart';
import '../../../../support/fake_ticker.dart';

class _MockSaveLastPlayed extends Mock implements SaveLastPlayed {}

/// A session repository that keeps the last played time in memory, to see
/// what is left after the game stops without saving.
class _MemoryRepository implements SessionRepository {
  DateTime? lastPlayedAt;

  @override
  Future<Either<Failure, SessionSnapshot>> getSnapshot() async => right(
    SessionSnapshot(
      lastPlayedAt: lastPlayedAt,
      hasSavedGame: lastPlayedAt != null,
    ),
  );

  @override
  Future<Either<Failure, Unit>> saveLastPlayedAt(DateTime time) async {
    lastPlayedAt = time;
    return right(unit);
  }

  @override
  Future<Either<Failure, DevTimeState>> getDevTimeState() async =>
      right(DevTimeState.normal);

  @override
  Future<Either<Failure, Unit>> saveDevTimeState(DevTimeState state) async =>
      right(unit);
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  const rules = TimeRules(
    stepMinutes: 15,
    maxCatchUpDays: 60,
    autosaveSeconds: 30,
  );
  final start = DateTime(2026, 3, 10, 12);

  late _MockSaveLastPlayed save;
  late FakeTicker ticker;
  late FakeGameClock clock;
  late FakeAppLogger logger;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    save = _MockSaveLastPlayed();
    ticker = FakeTicker();
    clock = FakeGameClock(start);
    logger = FakeAppLogger();

    when(() => save(any())).thenAnswer((_) async => right(unit));
  });

  tearDown(() => ticker.close());

  AutosaveBloc bloc({UseCase<Unit, NoParams>? saveUseCase}) => AutosaveBloc(
    saveLastPlayed: saveUseCase ?? save,
    ticker: ticker,
    clock: clock,
    rules: rules,
    logger: logger,
  );

  AutosaveState saving() => const AutosaveState(status: AutosaveStatus.saving);
  AutosaveState saved(DateTime time) =>
      AutosaveState(status: AutosaveStatus.saved, lastSavedAt: time);

  test('starts idle, with nothing saved', () {
    expect(bloc().state, const AutosaveState());
    expect(bloc().state.lastSavedAt, isNull);
  });

  group('while the app is in the foreground', () {
    test(
      'asks the ticker for one tick every 30 seconds and saves nothing yet',
      () async {
        final autosave = bloc()..add(const AutosaveStarted());
        await settle();

        expect(ticker.intervals, [const Duration(seconds: 30)]);
        expect(ticker.hasListener, isTrue);
        expect(autosave.state, const AutosaveState());
        verifyNever(() => save(any()));
        await autosave.close();
      },
    );

    blocTest<AutosaveBloc, AutosaveState>(
      'saves at every tick',
      build: bloc,
      act: (b) async {
        b.add(const AutosaveStarted());
        await settle();
        ticker.tick();
        await settle();
        clock.advance(const Duration(seconds: 30));
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      expect: () => [
        saving(),
        saved(start),
        AutosaveState(status: AutosaveStatus.saving, lastSavedAt: start),
        saved(start.add(const Duration(seconds: 30))),
      ],
      verify: (_) => verify(() => save(any())).called(2),
    );

    blocTest<AutosaveBloc, AutosaveState>(
      'starting twice still listens to a single ticker',
      build: bloc,
      act: (b) async {
        b
          ..add(const AutosaveStarted())
          ..add(const AutosaveStarted());
        await settle();
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      verify: (_) {
        expect(ticker.intervals, hasLength(1));
        verify(() => save(any())).called(1);
      },
    );

    blocTest<AutosaveBloc, AutosaveState>(
      'the interval comes from the time rules',
      build: () => AutosaveBloc(
        saveLastPlayed: save,
        ticker: ticker,
        clock: clock,
        rules: const TimeRules(
          stepMinutes: 15,
          maxCatchUpDays: 60,
          autosaveSeconds: 7,
        ),
        logger: logger,
      ),
      act: (b) => b.add(const AutosaveStarted()),
      wait: const Duration(milliseconds: 5),
      verify: (_) => expect(ticker.intervals, [const Duration(seconds: 7)]),
    );
  });

  group('when the app leaves the foreground', () {
    for (final lifecycle in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.detached,
    ]) {
      blocTest<AutosaveBloc, AutosaveState>(
        'saves at once when it becomes $lifecycle',
        build: bloc,
        act: (b) async {
          b.add(const AutosaveStarted());
          await settle();
          b.add(AppLifecycleChanged(lifecycle));
        },
        wait: const Duration(milliseconds: 10),
        expect: () => [saving(), saved(start)],
        verify: (_) => verify(() => save(any())).called(1),
      );
    }

    test('stops the ticks, so nothing is saved in the background', () async {
      final autosave = bloc()..add(const AutosaveStarted());
      await settle();
      expect(ticker.hasListener, isTrue);

      autosave.add(const AppLifecycleChanged(AppLifecycleState.paused));
      await settle();
      expect(ticker.hasListener, isFalse);

      ticker
        ..tick()
        ..tick();
      await settle();

      verify(() => save(any())).called(1);
      await autosave.close();
    });
  });

  group('when the app comes back', () {
    test('saves nothing extra and starts ticking again', () async {
      final autosave = bloc()..add(const AutosaveStarted());
      await settle();
      autosave.add(const AppLifecycleChanged(AppLifecycleState.paused));
      await settle();
      expect(ticker.hasListener, isFalse);

      autosave.add(const AppLifecycleChanged(AppLifecycleState.resumed));
      await settle();

      verify(() => save(any())).called(1);
      expect(ticker.hasListener, isTrue);
      expect(ticker.intervals, hasLength(2));
      await autosave.close();
    });

    blocTest<AutosaveBloc, AutosaveState>(
      'saves again at the next tick',
      build: bloc,
      act: (b) async {
        b.add(const AutosaveStarted());
        await settle();
        b.add(const AppLifecycleChanged(AppLifecycleState.paused));
        await settle();
        b.add(const AppLifecycleChanged(AppLifecycleState.resumed));
        await settle();
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      verify: (_) => verify(() => save(any())).called(2),
    );

    blocTest<AutosaveBloc, AutosaveState>(
      'resuming without ever being started does not start the saving',
      build: bloc,
      act: (b) => b.add(const AppLifecycleChanged(AppLifecycleState.resumed)),
      wait: const Duration(milliseconds: 5),
      verify: (_) => verifyNever(() => save(any())),
    );
  });

  group('when saving fails', () {
    blocTest<AutosaveBloc, AutosaveState>(
      'the state is a failure and the error is logged',
      setUp: () => when(() => save(any())).thenAnswer(
        (_) async => left(const StorageFailure('disk full')),
      ),
      build: bloc,
      act: (b) async {
        b.add(const AutosaveStarted());
        await settle();
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      expect: () => [
        saving(),
        const AutosaveState(status: AutosaveStatus.failure),
      ],
      verify: (_) => expect(logger.errors, hasLength(1)),
    );

    blocTest<AutosaveBloc, AutosaveState>(
      'keeps the last time that was saved',
      setUp: () {
        var calls = 0;
        when(() => save(any())).thenAnswer((_) async {
          calls++;
          return calls == 1
              ? right(unit)
              : left(const StorageFailure('disk full'));
        });
      },
      build: bloc,
      act: (b) async {
        b.add(const AutosaveStarted());
        await settle();
        ticker.tick();
        await settle();
        clock.advance(const Duration(seconds: 30));
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      expect: () => [
        saving(),
        saved(start),
        AutosaveState(status: AutosaveStatus.saving, lastSavedAt: start),
        AutosaveState(status: AutosaveStatus.failure, lastSavedAt: start),
      ],
    );

    blocTest<AutosaveBloc, AutosaveState>(
      'tries again at the next tick and recovers',
      setUp: () {
        var calls = 0;
        when(() => save(any())).thenAnswer((_) async {
          calls++;
          return calls == 1
              ? left(const StorageFailure('disk full'))
              : right(unit);
        });
      },
      build: bloc,
      act: (b) async {
        b.add(const AutosaveStarted());
        await settle();
        ticker.tick();
        await settle();
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      verify: (b) {
        expect(b.state.status, AutosaveStatus.saved);
        expect(logger.errors, hasLength(1));
      },
    );

    blocTest<AutosaveBloc, AutosaveState>(
      'logs nothing when saving works',
      build: bloc,
      act: (b) async {
        b.add(const AutosaveStarted());
        await settle();
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      verify: (_) => expect(logger.calls, isEmpty),
    );
  });

  group('saves never overlap', () {
    test('a pause during a periodic save waits for it to finish', () async {
      final first = Completer<Either<Failure, Unit>>();
      var started = 0;
      when(() => save(any())).thenAnswer((_) {
        started++;
        return started == 1
            ? first.future
            : Future.value(right<Failure, Unit>(unit));
      });
      final autosave = bloc()..add(const AutosaveStarted());
      await settle();

      ticker.tick();
      autosave.add(const AppLifecycleChanged(AppLifecycleState.paused));
      await settle();
      expect(started, 1, reason: 'the second save started too early');

      first.complete(right(unit));
      await settle();
      expect(started, 2);
      await autosave.close();
    });

    test('many ticks in a row are saved one after the other', () async {
      var running = 0;
      var mostAtOnce = 0;
      when(() => save(any())).thenAnswer((_) async {
        running++;
        if (running > mostAtOnce) mostAtOnce = running;
        await Future<void>.delayed(const Duration(milliseconds: 2));
        running--;
        return right(unit);
      });
      final autosave = bloc()..add(const AutosaveStarted());
      await settle();

      for (var i = 0; i < 5; i++) {
        ticker.tick();
      }
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(mostAtOnce, 1);
      verify(() => save(any())).called(5);
      await autosave.close();
    });
  });

  group('closing the bloc', () {
    test('stops listening to the ticker', () async {
      final autosave = bloc()..add(const AutosaveStarted());
      await settle();
      expect(ticker.hasListener, isTrue);

      await autosave.close();

      expect(ticker.hasListener, isFalse);
    });
  });

  group('if the game stops without a chance to save', () {
    test('at most 30 seconds of play are lost', () async {
      final repository = _MemoryRepository();
      final autosave = AutosaveBloc(
        saveLastPlayed: SaveLastPlayed(repository: repository, clock: clock),
        ticker: ticker,
        clock: clock,
        rules: rules,
        logger: logger,
      )..add(const AutosaveStarted());
      await settle();

      // Played for a while with a save every 30 seconds...
      for (var i = 0; i < 4; i++) {
        clock.advance(const Duration(seconds: 30));
        ticker.tick();
        await settle();
      }
      // ...and the game dies 20 seconds after the last save.
      clock.advance(const Duration(seconds: 20));
      final crashedAt = clock.now();

      final lost = crashedAt.difference(repository.lastPlayedAt!);
      expect(lost, lessThanOrEqualTo(const Duration(seconds: 30)));
      expect(lost, const Duration(seconds: 20));
      await autosave.close();
    });

    test('the saved time keeps moving forward with every save', () async {
      final repository = _MemoryRepository();
      final autosave = AutosaveBloc(
        saveLastPlayed: SaveLastPlayed(repository: repository, clock: clock),
        ticker: ticker,
        clock: clock,
        rules: rules,
        logger: logger,
      )..add(const AutosaveStarted());
      await settle();

      final saved = <DateTime>[];
      for (var i = 0; i < 3; i++) {
        clock.advance(const Duration(seconds: 30));
        ticker.tick();
        await settle();
        saved.add(repository.lastPlayedAt!);
      }

      expect(saved, [
        start.add(const Duration(seconds: 30)),
        start.add(const Duration(seconds: 60)),
        start.add(const Duration(seconds: 90)),
      ]);
      await autosave.close();
    });
  });

  group('AutosaveState', () {
    test('compares by value', () {
      expect(const AutosaveState(), const AutosaveState());
      expect(saved(start), saved(start));
      expect(saved(start), isNot(saved(start.add(const Duration(seconds: 1)))));
      expect(saving(), isNot(const AutosaveState()));
    });
  });

  group('suspended (after a simulated absence)', () {
    test('a tick no longer saves', () async {
      final b = bloc()..add(const AutosaveStarted());
      await settle();

      b.add(const AutosaveSuspended());
      await settle();
      ticker.tick();
      await settle();

      verifyNever(() => save(any()));
      await b.close();
    });

    test('going to the background no longer saves', () async {
      final b = bloc()..add(const AutosaveStarted());
      await settle();

      b
        ..add(const AutosaveSuspended())
        ..add(const AppLifecycleChanged(AppLifecycleState.paused))
        ..add(const AppLifecycleChanged(AppLifecycleState.detached));
      await settle();

      verifyNever(() => save(any()));
      await b.close();
    });

    test(
      'stops ticking and does not tick again when the app resumes',
      () async {
        final b = bloc()..add(const AutosaveStarted());
        await settle();
        expect(ticker.hasListener, isTrue);

        b.add(const AutosaveSuspended());
        await settle();
        expect(ticker.hasListener, isFalse);

        b.add(const AppLifecycleChanged(AppLifecycleState.resumed));
        await settle();
        expect(ticker.hasListener, isFalse);
        await b.close();
      },
    );

    test('starting after being suspended does not start ticking', () async {
      final b = bloc()..add(const AutosaveSuspended());
      await settle();

      b.add(const AutosaveStarted());
      await settle();

      expect(ticker.hasListener, isFalse);
      await b.close();
    });

    test('a save that was already running is not affected', () async {
      final b = bloc()..add(const AutosaveStarted());
      await settle();
      ticker.tick();
      await settle();
      verify(() => save(any())).called(1);

      b.add(const AutosaveSuspended());
      await settle();
      ticker.tick();
      await settle();

      verifyNever(() => save(any()));
      expect(b.state.status, AutosaveStatus.saved);
      await b.close();
    });

    test('a new bloc, as after reopening the app, saves again', () async {
      final first = bloc()..add(const AutosaveSuspended());
      await settle();
      await first.close();

      final second = bloc()..add(const AutosaveStarted());
      await settle();
      ticker.tick();
      await settle();

      verify(() => save(any())).called(1);
      await second.close();
    });

    test('the simulated absence survives until the game is reopened', () async {
      final repository = _MemoryRepository()
        ..lastPlayedAt = start.subtract(const Duration(days: 3));
      final real = SaveLastPlayed(repository: repository, clock: clock);
      final b = bloc(saveUseCase: real)..add(const AutosaveStarted());
      await settle();

      b.add(const AutosaveSuspended());
      await settle();
      ticker.tick();
      b.add(const AppLifecycleChanged(AppLifecycleState.paused));
      await settle();

      expect(repository.lastPlayedAt, start.subtract(const Duration(days: 3)));
      await b.close();
    });
  });
}
