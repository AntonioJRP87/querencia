import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/time/catch_up.dart';
import 'package:querencia/features/home_test/presentation/bloc/home_test_bloc.dart';

import '../../../../support/fake_game_clock.dart';
import '../../../../support/fake_ticker.dart';

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  final start = DateTime(2026, 3, 10, 12);

  late FakeGameClock clock;
  late FakeTicker ticker;

  setUp(() {
    clock = FakeGameClock(start);
    ticker = FakeTicker();
  });

  tearDown(() => ticker.close());

  HomeTestBloc bloc() => HomeTestBloc(clock: clock, ticker: ticker);

  HomeTestState stateWith({
    DateTime? now,
    DateTime? previous,
    int steps = 0,
    bool wasCapped = false,
    bool clockWentBack = false,
  }) => HomeTestState(
    now: now ?? start,
    previousLastPlayedAt: previous,
    steps: steps,
    wasCapped: wasCapped,
    clockWentBack: clockWentBack,
  );

  test('starts at the game time, with nothing recovered', () {
    expect(bloc().state, stateWith());
    expect(bloc().state.previousLastPlayedAt, isNull);
  });

  group('HomeTestStarted', () {
    blocTest<HomeTestBloc, HomeTestState>(
      'on the first opening there is no last played time and no steps',
      build: bloc,
      act: (b) => b.add(const HomeTestStarted(CatchUp.none())),
      expect: () => [stateWith()],
    );

    blocTest<HomeTestBloc, HomeTestState>(
      'shows the last played time and the steps that were recovered',
      build: bloc,
      act: (b) => b.add(
        HomeTestStarted(
          CatchUp(
            previousLastPlayedAt: DateTime(2026, 3, 10, 10),
            elapsed: const Duration(hours: 2),
            steps: 8,
            wasCapped: false,
            clockWentBack: false,
          ),
        ),
      ),
      expect: () => [stateWith(previous: DateTime(2026, 3, 10, 10), steps: 8)],
    );

    blocTest<HomeTestBloc, HomeTestState>(
      'flags an absence that was capped',
      build: bloc,
      act: (b) => b.add(
        HomeTestStarted(
          CatchUp(
            previousLastPlayedAt: DateTime(2025, 12),
            elapsed: const Duration(days: 60),
            steps: 5760,
            wasCapped: true,
            clockWentBack: false,
          ),
        ),
      ),
      expect: () => [
        stateWith(
          previous: DateTime(2025, 12),
          steps: 5760,
          wasCapped: true,
        ),
      ],
    );

    blocTest<HomeTestBloc, HomeTestState>(
      'flags a device clock that went back, with no steps',
      build: bloc,
      act: (b) => b.add(
        HomeTestStarted(
          CatchUp(
            previousLastPlayedAt: DateTime(2026, 3, 12),
            elapsed: Duration.zero,
            steps: 0,
            wasCapped: false,
            clockWentBack: true,
          ),
        ),
      ),
      expect: () => [
        stateWith(previous: DateTime(2026, 3, 12), clockWentBack: true),
      ],
    );

    test('asks the ticker for one tick every second', () async {
      final home = bloc()..add(const HomeTestStarted(CatchUp.none()));
      await settle();

      expect(ticker.intervals, [const Duration(seconds: 1)]);
      expect(ticker.hasListener, isTrue);
      await home.close();
    });

    test('starting twice still listens to a single ticker', () async {
      final home = bloc()
        ..add(const HomeTestStarted(CatchUp.none()))
        ..add(const HomeTestStarted(CatchUp.none()));
      await settle();

      expect(ticker.intervals, hasLength(1));
      await home.close();
    });
  });

  group('every tick', () {
    blocTest<HomeTestBloc, HomeTestState>(
      'updates the game time',
      build: bloc,
      act: (b) async {
        b.add(const HomeTestStarted(CatchUp.none()));
        await settle();
        clock.advance(const Duration(seconds: 1));
        ticker.tick();
        await settle();
        clock.advance(const Duration(seconds: 1));
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      expect: () => [
        stateWith(),
        stateWith(now: start.add(const Duration(seconds: 1))),
        stateWith(now: start.add(const Duration(seconds: 2))),
      ],
    );

    blocTest<HomeTestBloc, HomeTestState>(
      'keeps what was recovered at the start',
      build: bloc,
      act: (b) async {
        b.add(
          HomeTestStarted(
            CatchUp(
              previousLastPlayedAt: DateTime(2026, 3, 10, 10),
              elapsed: const Duration(hours: 2),
              steps: 8,
              wasCapped: false,
              clockWentBack: false,
            ),
          ),
        );
        await settle();
        clock.advance(const Duration(seconds: 1));
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      verify: (b) {
        expect(b.state.steps, 8);
        expect(b.state.previousLastPlayedAt, DateTime(2026, 3, 10, 10));
        expect(b.state.now, start.add(const Duration(seconds: 1)));
      },
    );

    blocTest<HomeTestBloc, HomeTestState>(
      'follows a game time that jumps, as with the dev tools',
      build: bloc,
      act: (b) async {
        b.add(const HomeTestStarted(CatchUp.none()));
        await settle();
        clock.advance(const Duration(days: 3));
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      verify: (b) => expect(b.state.now, start.add(const Duration(days: 3))),
    );

    blocTest<HomeTestBloc, HomeTestState>(
      'follows a game time that goes back',
      build: bloc,
      act: (b) async {
        b.add(const HomeTestStarted(CatchUp.none()));
        await settle();
        clock.set(DateTime(2026, 3, 9));
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      verify: (b) => expect(b.state.now, DateTime(2026, 3, 9)),
    );

    blocTest<HomeTestBloc, HomeTestState>(
      'does nothing if the time did not change',
      build: bloc,
      act: (b) async {
        b.add(const HomeTestStarted(CatchUp.none()));
        await settle();
        ticker.tick();
      },
      wait: const Duration(milliseconds: 10),
      expect: () => [stateWith()],
    );

    test('ticks before the start are not listened to', () async {
      final home = bloc();
      clock.advance(const Duration(seconds: 5));
      ticker.tick();
      await settle();

      expect(home.state, stateWith());
      expect(ticker.hasListener, isFalse);
      await home.close();
    });
  });

  group('closing the bloc', () {
    test('stops listening to the ticker', () async {
      final home = bloc()..add(const HomeTestStarted(CatchUp.none()));
      await settle();
      expect(ticker.hasListener, isTrue);

      await home.close();

      expect(ticker.hasListener, isFalse);
    });
  });

  group('HomeTestState', () {
    test('compares by value', () {
      expect(stateWith(steps: 2), stateWith(steps: 2));
      expect(stateWith(steps: 2), isNot(stateWith(steps: 3)));
      expect(
        stateWith(),
        isNot(stateWith(now: start.add(const Duration(seconds: 1)))),
      );
      expect(stateWith(), isNot(stateWith(wasCapped: true)));
      expect(stateWith(), isNot(stateWith(clockWentBack: true)));
      expect(stateWith(), isNot(stateWith(previous: start)));
    });
  });
}
