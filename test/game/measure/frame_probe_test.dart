import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/game/measure/frame_probe.dart';
import 'package:querencia/game/measure/frame_samples.dart';

class _Clock implements MeasureClock {
  int now = 0;

  @override
  int get micros => now;
}

void main() {
  late _Clock clock;
  late FrameProbe probe;

  FrameProbe build({
    Duration warmup = const Duration(seconds: 5),
    Duration capture = const Duration(seconds: 20),
    int repetitions = 3,
  }) => FrameProbe(
    clock: clock,
    warmup: warmup,
    capture: capture,
    repetitions: repetitions,
  );

  setUp(() {
    clock = _Clock();
    probe = build();
  });

  /// One frame: [logicMs] in the update and [drawMs] in the render, then the
  /// engine time of [dt] seconds goes by.
  void frame({double logicMs = 1, double drawMs = 2, double dt = 0.1}) {
    probe.beginUpdate();
    clock.now += (logicMs * 1000).round();
    probe
      ..endUpdate()
      ..beginRender();
    clock.now += (drawMs * 1000).round();
    probe
      ..endRender()
      ..advance(dt);
  }

  void seconds(double total, {double dt = 0.1, double logicMs = 1}) {
    for (var t = 0.0; t < total - 1e-9; t += dt) {
      frame(dt: dt, logicMs: logicMs);
    }
  }

  group('the phases', () {
    test('it is idle until it is started', () {
      expect(probe.status.phase, ProbePhase.idle);
      expect(probe.report, isNull);
    });

    test('it starts by warming up the first repetition', () {
      probe.start(animals: 30);

      expect(probe.status.phase, ProbePhase.warming);
      expect(probe.status.repetition, 1);
      expect(probe.status.repetitions, 3);
      expect(probe.status.secondsLeft, 5);
    });

    test('after 5 s of warm-up it captures for 20 s', () {
      probe.start(animals: 30);

      seconds(4.9);
      expect(probe.status.phase, ProbePhase.warming);
      seconds(0.2);
      expect(probe.status.phase, ProbePhase.capturing);
      expect(probe.status.secondsLeft, closeTo(19.9, 0.15));
    });

    test('three repetitions, each with its warm-up and its capture', () {
      probe.start(animals: 30);
      final phases = <(ProbePhase, int)>[];

      for (var i = 0; i < 760; i++) {
        frame();
        final status = probe.status;
        if (phases.isEmpty ||
            phases.last != (status.phase, status.repetition)) {
          phases.add((status.phase, status.repetition));
        }
      }

      expect(phases, [
        (ProbePhase.warming, 1),
        (ProbePhase.capturing, 1),
        (ProbePhase.warming, 2),
        (ProbePhase.capturing, 2),
        (ProbePhase.warming, 3),
        (ProbePhase.capturing, 3),
        (ProbePhase.done, 3),
      ]);
    });

    test('it is done after 75 s and says so', () {
      probe.start(animals: 30);

      seconds(75.2);

      expect(probe.status.phase, ProbePhase.done);
      expect(probe.report, isNotNull);
    });

    test('nothing more happens once it is done', () {
      probe.start(animals: 30);
      seconds(76);
      final report = probe.report;

      seconds(30);

      expect(probe.report, same(report));
      expect(probe.status.phase, ProbePhase.done);
    });

    test('starting again begins a new measure and forgets the last one', () {
      probe.start(animals: 30);
      seconds(76);

      probe.start(animals: 10);

      expect(probe.status.phase, ProbePhase.warming);
      expect(probe.report, isNull);
    });

    test('cancelling goes back to idle with no report', () {
      probe.start(animals: 30);
      seconds(10);

      probe.cancel();

      expect(probe.status.phase, ProbePhase.idle);
      expect(probe.report, isNull);
      seconds(100);
      expect(probe.report, isNull);
    });

    test('time that is not a number or goes back does not advance it', () {
      probe
        ..start(animals: 30)
        ..advance(double.nan)
        ..advance(-1)
        ..advance(double.infinity);

      expect(probe.status.secondsLeft, 5);
    });

    test('a very long frame does not skip a whole phase more than once', () {
      probe
        ..start(animals: 30)
        ..advance(100);

      // The excess does not leak into the next phase: it is a bad frame.
      expect(probe.status.phase, ProbePhase.capturing);
      expect(probe.status.secondsLeft, 20);
    });

    test(
      'statuses are announced when the phase changes and every second',
      () async {
        final seen = <ProbeStatus>[];
        final subscription = probe.statuses.listen(seen.add);
        probe.start(animals: 30);

        seconds(7);
        await Future<void>.delayed(Duration.zero);
        await subscription.cancel();

        expect(seen.first.phase, ProbePhase.warming);
        expect(seen.any((s) => s.phase == ProbePhase.capturing), isTrue);
        // About one per second, not one per frame.
        expect(seen.length, lessThan(15));
      },
    );
  });

  group('what it measures', () {
    test('it measures nothing while it warms up', () {
      probe.start(animals: 30);
      seconds(5, logicMs: 50);
      seconds(20, logicMs: 2);
      seconds(5, logicMs: 50);
      seconds(20, logicMs: 2);
      seconds(5, logicMs: 50);
      seconds(20, logicMs: 2);

      final report = probe.report!;

      expect(report.runs, hasLength(3));
      for (final run in report.runs) {
        expect(run.logic.max, closeTo(2, 1e-9));
        expect(run.logic.count, closeTo(200, 2));
      }
    });

    test('it separates the logic from the drawing', () {
      probe.start(animals: 30);
      seconds(5);
      for (var i = 0; i < 200; i++) {
        frame(logicMs: 3, drawMs: 7);
      }

      for (var i = 0; i < 2; i++) {
        seconds(25);
      }
      final run = probe.report!.runs.first;

      expect(run.logic.mean, closeTo(3, 1e-9));
      expect(run.draw.mean, closeTo(7, 1e-9));
    });

    test('it gives the mean and the p95 of the time of the frames', () {
      probe.start(animals: 30);
      seconds(5);
      for (var i = 0; i < 100; i++) {
        frame();
        probe.addTiming(
          raster: const Duration(milliseconds: 4),
          total: Duration(milliseconds: i < 95 ? 10 : 30),
        );
      }
      seconds(10);
      seconds(60);

      final run = probe.report!.runs.first;

      expect(run.frame.count, 100);
      expect(run.frame.p95, 10);
      expect(run.frame.mean, closeTo(11, 1e-9));
      expect(run.frame.max, 30);
      expect(run.raster.mean, 4);
    });

    test('a timing that comes while it is not capturing is left out', () {
      probe
        ..addTiming(
          raster: const Duration(milliseconds: 4),
          total: const Duration(milliseconds: 10),
        )
        ..start(animals: 30)
        ..addTiming(
          raster: const Duration(milliseconds: 4),
          total: const Duration(milliseconds: 10),
        );
      seconds(80);

      expect(probe.report!.runs.first.frame, MetricSummary.empty);
    });

    test('it keeps the animals of the scene and how many were seen', () {
      probe.start(animals: 30);
      seconds(5);
      for (var i = 0; i < 4; i++) {
        probe.recordVisible(visible: 26 + i, total: 30);
        frame();
      }
      seconds(80);

      final run = probe.report!.runs.first;

      expect(probe.report!.animals, 30);
      expect(run.meanVisible, closeTo(27.5, 1e-9));
    });

    test('a measure that is read before it is capturing has no runs', () {
      probe.start(animals: 30);
      seconds(10);
      probe.cancel();

      expect(probe.report, isNull);
    });

    test('the repetitions are separate runs, each with its own numbers', () {
      probe.start(animals: 30);
      for (final logic in [1.0, 2.0, 3.0]) {
        seconds(5);
        seconds(20, logicMs: logic);
      }

      final runs = probe.report!.runs;

      expect([for (final r in runs) r.logic.mean], [1, 2, 3]);
      expect(probe.report!.logic.mean, closeTo(2, 1e-9));
    });
  });

  group('with other times', () {
    test('the warm-up, the capture and the repetitions can change', () {
      probe = build(
        warmup: const Duration(seconds: 1),
        capture: const Duration(seconds: 2),
        repetitions: 2,
      )..start(animals: 1);

      seconds(6.1);

      expect(probe.status.phase, ProbePhase.done);
      expect(probe.report!.runs, hasLength(2));
    });
  });
}
