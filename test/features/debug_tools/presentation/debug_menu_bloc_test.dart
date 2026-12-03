import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/core/time/adjustable_game_clock.dart';
import 'package:querencia/features/debug_tools/presentation/bloc/debug_menu_bloc.dart';
import 'package:querencia/features/session/domain/entities/invalid_absence_failure.dart';
import 'package:querencia/features/session/domain/usecases/simulate_absence.dart';
import 'package:querencia/features/session/presentation/bloc/autosave_bloc.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';

import '../../../support/fake_app_logger.dart';
import '../../../support/fake_game_clock.dart';

class _MockSimulateAbsence extends Mock implements SimulateAbsence {}

class _MockAutosaveBloc extends MockBloc<AutosaveEvent, AutosaveState>
    implements AutosaveBloc {}

class _MockLocaleBloc extends MockBloc<LocaleEvent, LocaleState>
    implements LocaleBloc {}

void main() {
  final start = DateTime(2026, 3, 10, 12);

  late FakeGameClock base;
  late AdjustableGameClock clock;
  late _MockSimulateAbsence simulate;
  late _MockAutosaveBloc autosave;
  late _MockLocaleBloc locale;
  late FakeAppLogger logger;
  late List<String> order;
  late List<(int, Duration)> savedStates;

  setUpAll(() {
    registerFallbackValue(const AutosaveStarted());
    registerFallbackValue(const LocaleStarted());
  });

  setUp(() {
    base = FakeGameClock(start);
    savedStates = [];
    clock = AdjustableGameClock(
      base: base,
      onChanged: (speed, offset) => savedStates.add((speed, offset)),
    );
    simulate = _MockSimulateAbsence();
    autosave = _MockAutosaveBloc();
    locale = _MockLocaleBloc();
    logger = FakeAppLogger();
    order = [];

    when(() => simulate(any())).thenAnswer((_) async {
      order.add('simulate');
      return right(unit);
    });
    when(() => autosave.add(any())).thenAnswer((call) {
      if (call.positionalArguments.first is AutosaveSuspended) {
        order.add('suspend');
      }
    });
  });

  DebugMenuBloc bloc() => DebugMenuBloc(
    clock: clock,
    simulateAbsence: simulate,
    autosaveBloc: autosave,
    localeBloc: locale,
    logger: logger,
  );

  test('starts with the speed of the clock', () {
    expect(bloc().state, const DebugMenuState());
    clock.setSpeed(60);
    expect(bloc().state.speed, 60);
  });

  group('speed', () {
    for (final speed in [60, 1440, 1]) {
      blocTest<DebugMenuBloc, DebugMenuState>(
        'x$speed is set on the clock and shown',
        build: bloc,
        act: (b) => b.add(DebugMenuEvent.speedSelected(speed)),
        expect: () => [DebugMenuState(speed: speed)],
        verify: (_) => expect(clock.speed, speed),
      );
    }

    blocTest<DebugMenuBloc, DebugMenuState>(
      'a speed that the clock does not accept fails and is logged',
      build: bloc,
      act: (b) => b.add(const DebugMenuEvent.speedSelected(7)),
      expect: () => [const DebugMenuState(failed: true)],
      verify: (_) {
        expect(clock.speed, 1);
        expect(logger.errors, hasLength(1));
      },
    );

    blocTest<DebugMenuBloc, DebugMenuState>(
      'a later success clears the failure',
      build: bloc,
      act: (b) => b
        ..add(const DebugMenuEvent.speedSelected(7))
        ..add(const DebugMenuEvent.speedSelected(60)),
      expect: () => [
        const DebugMenuState(failed: true),
        const DebugMenuState(speed: 60),
      ],
    );
  });

  group('skipping days', () {
    blocTest<DebugMenuBloc, DebugMenuState>(
      'moves the clock forward',
      build: bloc,
      act: (b) => b.add(const DebugMenuEvent.daysSkipped(3)),
      expect: () => <DebugMenuState>[],
      verify: (_) => expect(clock.now(), start.add(const Duration(days: 3))),
    );

    blocTest<DebugMenuBloc, DebugMenuState>(
      'days that make no sense fail, are logged and move nothing',
      build: bloc,
      act: (b) => b.add(const DebugMenuEvent.daysSkipped(0)),
      expect: () => [const DebugMenuState(failed: true)],
      verify: (_) {
        expect(clock.now(), start);
        expect(logger.errors, hasLength(1));
      },
    );
  });

  group('simulating an absence', () {
    blocTest<DebugMenuBloc, DebugMenuState>(
      'asks the use case for the days and says to reopen the app',
      build: bloc,
      act: (b) => b.add(const DebugMenuEvent.absenceSimulated(3)),
      expect: () => [const DebugMenuState(absenceSimulated: true)],
      verify: (_) => verify(() => simulate(3)).called(1),
    );

    blocTest<DebugMenuBloc, DebugMenuState>(
      'suspends the autosave before writing, so nothing overwrites it',
      build: bloc,
      act: (b) => b.add(const DebugMenuEvent.absenceSimulated(3)),
      verify: (_) {
        expect(order, ['suspend', 'simulate']);
        verify(
          () => autosave.add(any(that: isA<AutosaveSuspended>())),
        ).called(1);
      },
    );

    blocTest<DebugMenuBloc, DebugMenuState>(
      'a failure of the use case is logged and the app is not told '
      'to reopen',
      setUp: () => when(() => simulate(any())).thenAnswer(
        (_) async => left(const StorageFailure('cannot save')),
      ),
      build: bloc,
      act: (b) => b.add(const DebugMenuEvent.absenceSimulated(3)),
      expect: () => [const DebugMenuState(failed: true)],
      verify: (_) {
        expect(logger.errors, hasLength(1));
        expect(logger.errors.single.message, contains('cannot save'));
      },
    );

    blocTest<DebugMenuBloc, DebugMenuState>(
      'days that are not allowed fail and are logged',
      setUp: () => when(() => simulate(any())).thenAnswer(
        (_) async => left(const InvalidAbsenceFailure(0)),
      ),
      build: bloc,
      act: (b) => b.add(const DebugMenuEvent.absenceSimulated(0)),
      expect: () => [const DebugMenuState(failed: true)],
      verify: (_) => expect(logger.errors, hasLength(1)),
    );

    blocTest<DebugMenuBloc, DebugMenuState>(
      'the speed that was chosen is kept',
      build: bloc,
      act: (b) => b
        ..add(const DebugMenuEvent.speedSelected(60))
        ..add(const DebugMenuEvent.absenceSimulated(2)),
      expect: () => [
        const DebugMenuState(speed: 60),
        const DebugMenuState(speed: 60, absenceSimulated: true),
      ],
    );
  });

  group('the accelerated time and a simulated absence', () {
    blocTest<DebugMenuBloc, DebugMenuState>(
      'the offset of the clock is saved when the absence is simulated, so '
      'the progress made since the last change is not lost',
      setUp: () {
        clock.setSpeed(1440);
        savedStates.clear();
        base.advance(const Duration(minutes: 5));
      },
      build: bloc,
      act: (b) => b.add(const DebugMenuEvent.absenceSimulated(3)),
      verify: (_) => expect(savedStates, [
        (1440, const Duration(days: 5) - const Duration(minutes: 5)),
      ]),
    );

    blocTest<DebugMenuBloc, DebugMenuState>(
      'nothing is saved if the absence could not be simulated',
      setUp: () => when(() => simulate(any())).thenAnswer(
        (_) async => left(const StorageFailure('cannot save')),
      ),
      build: bloc,
      act: (b) => b.add(const DebugMenuEvent.absenceSimulated(3)),
      verify: (_) => expect(savedStates, isEmpty),
    );
  });

  group('language', () {
    for (final language in AppLanguage.values) {
      blocTest<DebugMenuBloc, DebugMenuState>(
        'the choice of ${language.code} is sent to the language bloc',
        build: bloc,
        act: (b) => b.add(DebugMenuEvent.languageSelected(language)),
        expect: () => <DebugMenuState>[],
        verify: (_) => verify(
          () => locale.add(LocaleChanged(language)),
        ).called(1),
      );
    }
  });
}
