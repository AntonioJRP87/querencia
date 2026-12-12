import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_bloc.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_event.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_state.dart';
import 'package:querencia/game/measure/frame_probe.dart';
import 'package:querencia/game/world_time/measure_light.dart';

import '../../../support/fake_app_logger.dart';

class _Clock implements MeasureClock {
  int now = 0;

  @override
  int get micros => now;
}

void main() {
  late _Clock clock;
  late FrameProbe probe;
  late FakeAppLogger logger;

  setUp(() {
    clock = _Clock();
    logger = FakeAppLogger();
    probe = FrameProbe(
      clock: clock,
      warmup: const Duration(seconds: 2),
      capture: const Duration(seconds: 3),
      repetitions: 2,
    );
  });

  MeasurementBloc build() => MeasurementBloc(probe: probe, logger: logger);

  /// One frame of [dt] seconds with [logicMs] of logic.
  void frame({double logicMs = 2, double dt = 0.5}) {
    probe.beginUpdate();
    clock.now += (logicMs * 1000).round();
    probe
      ..endUpdate()
      ..beginRender();
    clock.now += 3000;
    probe
      ..endRender()
      ..addTiming(
        raster: const Duration(milliseconds: 4),
        total: const Duration(milliseconds: 12),
      )
      ..advance(dt);
  }

  Future<void> frames(int count) async {
    for (var i = 0; i < count; i++) {
      frame();
      // The statuses come by the stream, a little after.
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('starts idle with the scene of 30 animals', () async {
    final bloc = build();

    expect(bloc.state, const MeasurementState.idle(animals: 30));
    await bloc.close();
  });

  group('choosing the scene', () {
    blocTest<MeasurementBloc, MeasurementState>(
      'the scene is kept in the state',
      build: build,
      act: (bloc) => bloc.add(const MeasurementEvent.sceneSelected(10)),
      expect: () => [const MeasurementState.idle(animals: 10)],
    );

    blocTest<MeasurementBloc, MeasurementState>(
      'only 1, 10, 20 or 30 animals can be chosen',
      build: build,
      act: (bloc) => bloc
        ..add(const MeasurementEvent.sceneSelected(7))
        ..add(const MeasurementEvent.sceneSelected(0))
        ..add(const MeasurementEvent.sceneSelected(31)),
      expect: () => <MeasurementState>[],
    );

    blocTest<MeasurementBloc, MeasurementState>(
      'it cannot be changed while it measures',
      build: build,
      act: (bloc) async {
        bloc.add(const MeasurementEvent.started());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const MeasurementEvent.sceneSelected(1));
      },
      expect: () => [isA<MeasurementWarming>()],
    );
  });

  group('choosing the light (spec 009, RNF-1, D-9)', () {
    blocTest<MeasurementBloc, MeasurementState>(
      'the light is kept in the state, and taken away with null',
      build: build,
      act: (bloc) => bloc
        ..add(const MeasurementEvent.lightSelected(MeasureLight.off))
        ..add(const MeasurementEvent.lightSelected(MeasureLight.stormNight))
        ..add(const MeasurementEvent.lightSelected(null)),
      expect: () => [
        const MeasurementState.idle(animals: 30, light: MeasureLight.off),
        const MeasurementState.idle(
          animals: 30,
          light: MeasureLight.stormNight,
        ),
        const MeasurementState.idle(animals: 30),
      ],
    );

    blocTest<MeasurementBloc, MeasurementState>(
      'a new scene keeps the light',
      build: build,
      act: (bloc) => bloc
        ..add(const MeasurementEvent.lightSelected(MeasureLight.stormNight))
        ..add(const MeasurementEvent.sceneSelected(10)),
      expect: () => [
        const MeasurementState.idle(
          animals: 30,
          light: MeasureLight.stormNight,
        ),
        const MeasurementState.idle(
          animals: 10,
          light: MeasureLight.stormNight,
        ),
      ],
    );

    blocTest<MeasurementBloc, MeasurementState>(
      'the measure keeps the light, which cannot be changed while it '
      'measures',
      build: build,
      act: (bloc) async {
        bloc.add(const MeasurementEvent.lightSelected(MeasureLight.off));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const MeasurementEvent.started());
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const MeasurementEvent.lightSelected(MeasureLight.stormNight),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const MeasurementEvent.cancelled());
      },
      expect: () => [
        const MeasurementState.idle(animals: 30, light: MeasureLight.off),
        const MeasurementState.warming(
          animals: 30,
          repetition: 1,
          repetitions: 2,
          secondsLeft: 2,
          light: MeasureLight.off,
        ),
        const MeasurementState.idle(animals: 30, light: MeasureLight.off),
      ],
    );

    test('the events and the states compare by value', () {
      expect(
        const MeasurementEvent.lightSelected(MeasureLight.off),
        const MeasurementEvent.lightSelected(MeasureLight.off),
      );
      expect(
        const MeasurementState.idle(animals: 1, light: MeasureLight.off),
        isNot(const MeasurementState.idle(animals: 1)),
      );
    });
  });

  group('measuring', () {
    blocTest<MeasurementBloc, MeasurementState>(
      'it warms up first, with the time left',
      build: build,
      act: (bloc) => bloc.add(const MeasurementEvent.started()),
      expect: () => [
        const MeasurementState.warming(
          animals: 30,
          repetition: 1,
          repetitions: 2,
          secondsLeft: 2,
        ),
      ],
      verify: (_) => expect(probe.status.phase, ProbePhase.warming),
    );

    test('it goes through every phase and ends with the report', () async {
      final bloc = build();
      final seen = <String>[];
      final sub = bloc.stream.listen((s) {
        final rep = s is MeasurementWarming
            ? s.repetition
            : s is MeasurementCapturing
            ? s.repetition
            : 0;
        final name = '${s.runtimeType}$rep';
        if (seen.isEmpty || seen.last != name) seen.add(name);
      });

      bloc.add(const MeasurementEvent.started());
      await Future<void>.delayed(Duration.zero);
      await frames(20);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(seen, [
        'MeasurementWarming1',
        'MeasurementCapturing1',
        'MeasurementWarming2',
        'MeasurementCapturing2',
        'MeasurementDone0',
      ]);
      await bloc.close();
    });

    test('the report is in the state when it is done', () async {
      final bloc = build()..add(const MeasurementEvent.started());
      await Future<void>.delayed(Duration.zero);
      await frames(20);
      await Future<void>.delayed(Duration.zero);

      final state = bloc.state;
      expect(state, isA<MeasurementDone>());
      final report = (state as MeasurementDone).report;
      expect(report.animals, 30);
      expect(report.runs, hasLength(2));
      expect(report.logic.mean, closeTo(2, 1e-9));
      expect(report.frame.p95, 12);
      await bloc.close();
    });

    test('what the report says goes to the log, one line for each '
        'repetition and one for all of them', () async {
      final bloc = build()..add(const MeasurementEvent.started());
      await Future<void>.delayed(Duration.zero);
      await frames(20);
      await Future<void>.delayed(Duration.zero);

      final lines = logger.calls
          .where((c) => c.level == 'info')
          .map((c) => c.message)
          .where((m) => m.startsWith('MEASURE'))
          .toList();

      expect(lines, hasLength(3));
      expect(lines[0], contains('animals=30'));
      expect(lines[0], contains('run=1/2'));
      expect(lines[0], contains('logic_mean=2.00'));
      expect(lines[0], contains('draw_mean=3.00'));
      expect(lines[0], contains('frame_p95=12.00'));
      expect(lines[1], contains('run=2/2'));
      expect(lines[2], contains('run=all'));
      // Without a light of the measure, the world of the hour.
      expect(lines.every((l) => l.contains('light=world')), isTrue);
      await bloc.close();
    });

    test('the log says the light of the measure (spec 009, RNF-1)', () async {
      final bloc = build()
        ..add(const MeasurementEvent.lightSelected(MeasureLight.stormNight))
        ..add(const MeasurementEvent.started());
      await Future<void>.delayed(Duration.zero);
      await frames(20);
      await Future<void>.delayed(Duration.zero);

      final lines = logger.calls
          .map((c) => c.message)
          .where((m) => m.startsWith('MEASURE'))
          .toList();
      expect(lines, hasLength(3));
      expect(lines.every((l) => l.contains('light=stormNight')), isTrue);
      await bloc.close();
    });

    blocTest<MeasurementBloc, MeasurementState>(
      'cancelling goes back to idle with the same scene',
      build: build,
      act: (bloc) async {
        bloc
          ..add(const MeasurementEvent.sceneSelected(20))
          ..add(const MeasurementEvent.started());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const MeasurementEvent.cancelled());
      },
      skip: 1,
      expect: () => [
        isA<MeasurementWarming>(),
        const MeasurementState.idle(animals: 20),
      ],
      verify: (_) => expect(probe.status.phase, ProbePhase.idle),
    );

    blocTest<MeasurementBloc, MeasurementState>(
      'starting again while it measures starts over',
      build: build,
      act: (bloc) async {
        bloc.add(const MeasurementEvent.started());
        await Future<void>.delayed(Duration.zero);
        await frames(3);
        bloc.add(const MeasurementEvent.started());
      },
      verify: (bloc) {
        expect(
          bloc.state,
          const MeasurementState.warming(
            animals: 30,
            repetition: 1,
            repetitions: 2,
            secondsLeft: 2,
          ),
        );
      },
    );

    test('after a report a new scene can be chosen and measured', () async {
      final bloc = build()..add(const MeasurementEvent.started());
      await Future<void>.delayed(Duration.zero);
      await frames(20);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, isA<MeasurementDone>());

      bloc.add(const MeasurementEvent.sceneSelected(1));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, const MeasurementState.idle(animals: 1));
      await bloc.close();
    });
  });

  test('the probe stops listening when the bloc is closed', () async {
    final bloc = build();

    await bloc.close();

    expect(probe.report, isNull);
    probe.start(animals: 1);
  });
}
