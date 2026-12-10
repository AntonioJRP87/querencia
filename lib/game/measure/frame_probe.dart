import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/scheduler.dart';
import 'package:querencia/game/measure/frame_samples.dart';

/// A clock that only goes forward, to time how long something takes: the
/// microseconds since it was made. It is not the time of the day, so the game
/// clock of the app is not involved (spec 008, RF-25).
abstract interface class MeasureClock {
  /// Microseconds since the clock started.
  int get micros;
}

/// The [MeasureClock] of a running app, over a [Stopwatch].
class StopwatchMeasureClock implements MeasureClock {
  /// Creates a clock that starts now.
  StopwatchMeasureClock() : _stopwatch = Stopwatch()..start();

  final Stopwatch _stopwatch;

  @override
  int get micros => _stopwatch.elapsedMicroseconds;
}

/// Where a measure is.
enum ProbePhase {
  /// Nothing is being measured.
  idle,

  /// The game runs so that it is warm, and nothing is kept.
  warming,

  /// The game runs and every frame is kept.
  capturing,

  /// Every repetition is done and there is a report.
  done,
}

/// How far a measure has got.
class ProbeStatus extends Equatable {
  /// Creates the status.
  const ProbeStatus({
    required this.phase,
    required this.repetition,
    required this.repetitions,
    required this.secondsLeft,
  });

  /// Nothing is being measured.
  static const ProbeStatus idle = ProbeStatus(
    phase: ProbePhase.idle,
    repetition: 0,
    repetitions: 0,
    secondsLeft: 0,
  );

  /// The phase.
  final ProbePhase phase;

  /// The repetition that is running, from 1.
  final int repetition;

  /// How many repetitions there are.
  final int repetitions;

  /// Seconds left of this phase of this repetition.
  final double secondsLeft;

  @override
  List<Object?> get props => [phase, repetition, repetitions, secondsLeft];
}

/// What one repetition measured.
class RunReport extends Equatable {
  /// Creates the report of one repetition.
  const RunReport({
    required this.logic,
    required this.draw,
    required this.raster,
    required this.frame,
    required this.meanVisible,
  });

  /// The time of `update` in milliseconds: the logic of the game.
  final MetricSummary logic;

  /// The time of `render` in milliseconds: building what is drawn.
  final MetricSummary draw;

  /// The time of the raster thread in milliseconds, as the engine says.
  final MetricSummary raster;

  /// The whole time of a frame in milliseconds, as the engine says: the one
  /// that has to stay under 16.6 ms.
  final MetricSummary frame;

  /// How many animals were drawn on average.
  final double meanVisible;

  @override
  List<Object?> get props => [logic, draw, raster, frame, meanVisible];
}

/// What a whole measure came to: every repetition and all of them together.
class ProbeReport extends Equatable {
  /// Creates the report.
  const ProbeReport({
    required this.animals,
    required this.runs,
    required this.logic,
    required this.draw,
    required this.raster,
    required this.frame,
  });

  /// How many animals the scene had.
  final int animals;

  /// One report for each repetition.
  final List<RunReport> runs;

  /// All the repetitions together.
  final MetricSummary logic;

  /// All the repetitions together.
  final MetricSummary draw;

  /// All the repetitions together.
  final MetricSummary raster;

  /// All the repetitions together.
  final MetricSummary frame;

  @override
  List<Object?> get props => [animals, runs, logic, draw, raster, frame];
}

class _Run {
  final List<double> logic = [];
  final List<double> draw = [];
  final List<double> raster = [];
  final List<double> frame = [];
  final List<int> visible = [];
}

/// Measures how long the frames of the game take (spec 008, RF-25): 5 seconds
/// of warm-up and 20 of capture, three times, with the logic and the drawing
/// apart and the time of the frames that the engine reports.
///
/// The game says when `update` and `render` begin and end and how much engine
/// time went by in each frame; the time of the frames comes from the engine
/// ([attach]). It reads no clock of the day: the durations come from a
/// [MeasureClock], and the phases from the time of the game.
class FrameProbe {
  /// Creates a probe. By default 5 s of warm-up, 20 s of capture and three
  /// repetitions, as the spec says.
  FrameProbe({
    required this._clock,
    this.warmup = const Duration(seconds: 5),
    this.capture = const Duration(seconds: 20),
    this.repetitions = 3,
  });

  /// The time every repetition runs before it keeps anything.
  final Duration warmup;

  /// The time every repetition keeps frames for.
  final Duration capture;

  /// How many times the scene is measured.
  final int repetitions;

  final MeasureClock _clock;
  final StreamController<ProbeStatus> _statuses =
      StreamController<ProbeStatus>.broadcast();

  ProbeStatus _status = ProbeStatus.idle;
  ProbeReport? _report;
  List<_Run> _runs = [];
  double _elapsed = 0;
  int _animals = 0;
  int _beganUpdate = 0;
  int _beganRender = 0;
  bool _attached = false;

  /// How far the measure has got.
  ProbeStatus get status => _status;

  /// Changes of [status]: every phase and every second.
  Stream<ProbeStatus> get statuses => _statuses.stream;

  /// What the last measure came to, or null if there is none yet.
  ProbeReport? get report => _report;

  /// Begins to measure a scene of [animals] animals. What there was is
  /// forgotten.
  void start({required int animals}) {
    _animals = animals;
    _report = null;
    _runs = [];
    _begin(1);
  }

  /// Stops measuring and forgets it.
  void cancel() {
    _runs = [];
    _report = null;
    _elapsed = 0;
    _set(ProbeStatus.idle);
  }

  /// Makes the probe listen to the times of the frames that the engine
  /// reports. Call [detach] when it is not needed.
  void attach() {
    if (_attached) return;
    _attached = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  /// Stops listening to the engine.
  void detach() {
    if (!_attached) return;
    _attached = false;
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
  }

  /// The logic of a frame begins.
  void beginUpdate() => _beganUpdate = _clock.micros;

  /// The logic of a frame ends.
  void endUpdate() {
    if (!_capturing) return;
    _run.logic.add((_clock.micros - _beganUpdate) / 1000);
  }

  /// The drawing of a frame begins.
  void beginRender() => _beganRender = _clock.micros;

  /// The drawing of a frame ends.
  void endRender() {
    if (!_capturing) return;
    _run.draw.add((_clock.micros - _beganRender) / 1000);
  }

  /// The engine says how long a frame took: [raster] on the raster thread and
  /// [total] from the beginning to the end.
  void addTiming({required Duration raster, required Duration total}) {
    if (!_capturing) return;
    _run.raster.add(raster.inMicroseconds / 1000);
    _run.frame.add(total.inMicroseconds / 1000);
  }

  /// How many animals of the scene were drawn in this frame.
  void recordVisible({required int visible, required int total}) {
    if (!_capturing) return;
    _run.visible.add(visible);
  }

  /// [dt] seconds of the game went by: the phases move on.
  void advance(double dt) {
    if (!dt.isFinite || dt <= 0) return;
    final phase = _status.phase;
    if (phase != ProbePhase.warming && phase != ProbePhase.capturing) return;

    _elapsed += dt;
    final limit = _limitOf(phase);
    if (_elapsed >= limit - 1e-9) {
      _next();
      return;
    }
    final left = limit - _elapsed;
    // Said once a second, not every frame.
    if (left.ceil() != _status.secondsLeft.ceil()) {
      _set(_withSeconds(left));
    }
  }

  bool get _capturing => _status.phase == ProbePhase.capturing;

  _Run get _run => _runs.last;

  double _limitOf(ProbePhase phase) =>
      (phase == ProbePhase.warming ? warmup : capture).inMicroseconds /
      Duration.microsecondsPerSecond;

  void _begin(int repetition) {
    _elapsed = 0;
    _set(
      ProbeStatus(
        phase: ProbePhase.warming,
        repetition: repetition,
        repetitions: repetitions,
        secondsLeft: _limitOf(ProbePhase.warming),
      ),
    );
  }

  void _next() {
    _elapsed = 0;
    if (_status.phase == ProbePhase.warming) {
      _runs.add(_Run());
      _set(
        ProbeStatus(
          phase: ProbePhase.capturing,
          repetition: _status.repetition,
          repetitions: repetitions,
          secondsLeft: _limitOf(ProbePhase.capturing),
        ),
      );
    } else if (_status.repetition < repetitions) {
      _begin(_status.repetition + 1);
    } else {
      _report = _buildReport();
      _set(
        ProbeStatus(
          phase: ProbePhase.done,
          repetition: repetitions,
          repetitions: repetitions,
          secondsLeft: 0,
        ),
      );
    }
  }

  ProbeStatus _withSeconds(double left) => ProbeStatus(
    phase: _status.phase,
    repetition: _status.repetition,
    repetitions: _status.repetitions,
    secondsLeft: left,
  );

  void _set(ProbeStatus status) {
    _status = status;
    if (!_statuses.isClosed) _statuses.add(status);
  }

  ProbeReport _buildReport() {
    List<double> all(List<double> Function(_Run run) pick) => [
      for (final run in _runs) ...pick(run),
    ];
    return ProbeReport(
      animals: _animals,
      runs: [
        for (final run in _runs)
          RunReport(
            logic: MetricSummary.of(run.logic),
            draw: MetricSummary.of(run.draw),
            raster: MetricSummary.of(run.raster),
            frame: MetricSummary.of(run.frame),
            meanVisible: run.visible.isEmpty
                ? 0
                : run.visible.fold<int>(0, (a, b) => a + b) /
                      run.visible.length,
          ),
      ],
      logic: MetricSummary.of(all((run) => run.logic)),
      draw: MetricSummary.of(all((run) => run.draw)),
      raster: MetricSummary.of(all((run) => run.raster)),
      frame: MetricSummary.of(all((run) => run.frame)),
    );
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      addTiming(raster: timing.rasterDuration, total: timing.totalSpan);
    }
  }

  /// Closes the stream of statuses. The probe is not used after this.
  Future<void> dispose() async {
    detach();
    await _statuses.close();
  }
}
