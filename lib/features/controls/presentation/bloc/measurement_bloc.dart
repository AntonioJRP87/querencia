import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_event.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_state.dart';
import 'package:querencia/game/measure/frame_probe.dart';
import 'package:querencia/game/measure/frame_samples.dart';

/// Drives the panel that measures the map with 1, 10, 20 or 30 animals. The
/// game feeds the [FrameProbe]; this only starts it and shows how far it is.
class MeasurementBloc extends Bloc<MeasurementEvent, MeasurementState> {
  /// Creates the bloc over the probe; the report goes to the logger.
  MeasurementBloc({required this._probe, required this._logger})
    : super(const MeasurementState.idle(animals: maxAnimals)) {
    on<MeasurementSceneSelected>(_onSceneSelected);
    on<MeasurementLightSelected>(_onLightSelected);
    on<MeasurementStarted>(_onStarted);
    on<MeasurementCancelled>(_onCancelled);
    on<MeasurementProbeChanged>(_onProbeChanged);
    _subscription = _probe.statuses.listen(
      (_) => add(const MeasurementProbeChanged()),
    );
  }

  /// The scenes that can be measured.
  static const List<int> scenes = [1, 10, 20, 30];

  /// The biggest scene, the one chosen at first.
  static const int maxAnimals = 30;

  final FrameProbe _probe;
  final AppLogger _logger;
  late final StreamSubscription<ProbeStatus> _subscription;

  void _onSceneSelected(
    MeasurementSceneSelected event,
    Emitter<MeasurementState> emit,
  ) {
    if (state.busy || !scenes.contains(event.animals)) return;
    if (state is MeasurementDone) _probe.cancel();
    emit(MeasurementState.idle(animals: event.animals, light: state.light));
  }

  void _onLightSelected(
    MeasurementLightSelected event,
    Emitter<MeasurementState> emit,
  ) {
    // The measure keeps the light it began with.
    if (state.busy) return;
    if (state is MeasurementDone) _probe.cancel();
    emit(MeasurementState.idle(animals: state.animals, light: event.light));
  }

  void _onStarted(MeasurementStarted event, Emitter<MeasurementState> emit) {
    _probe.start(animals: state.animals);
  }

  void _onCancelled(
    MeasurementCancelled event,
    Emitter<MeasurementState> emit,
  ) {
    _probe.cancel();
    emit(MeasurementState.idle(animals: state.animals, light: state.light));
  }

  void _onProbeChanged(
    MeasurementProbeChanged event,
    Emitter<MeasurementState> emit,
  ) {
    final status = _probe.status;
    final animals = state.animals;
    final light = state.light;
    switch (status.phase) {
      case ProbePhase.idle:
        // A scene chosen after a report is already idle.
        if (state.busy) {
          emit(MeasurementState.idle(animals: animals, light: light));
        }
      case ProbePhase.warming:
        emit(
          MeasurementState.warming(
            animals: animals,
            repetition: status.repetition,
            repetitions: status.repetitions,
            secondsLeft: status.secondsLeft.ceil(),
            light: light,
          ),
        );
      case ProbePhase.capturing:
        emit(
          MeasurementState.capturing(
            animals: animals,
            repetition: status.repetition,
            repetitions: status.repetitions,
            secondsLeft: status.secondsLeft.ceil(),
            light: light,
          ),
        );
      case ProbePhase.done:
        final report = _probe.report;
        if (report == null || state is MeasurementDone) return;
        _log(report);
        emit(
          MeasurementState.done(animals: animals, report: report, light: light),
        );
    }
  }

  // `developer.log` does not reach logcat, so the line is printed too: the
  // measure is read from there (dev flavor only).
  void _info(String line) {
    _logger.info(line);
    debugPrint(line);
  }

  void _log(ProbeReport report) {
    for (var i = 0; i < report.runs.length; i++) {
      final run = report.runs[i];
      _info(
        _line(
          report.animals,
          'run=${i + 1}/${report.runs.length}',
          logic: run.logic,
          draw: run.draw,
          raster: run.raster,
          frame: run.frame,
          visible: run.meanVisible,
        ),
      );
    }
    _info(
      _line(
        report.animals,
        'run=all',
        logic: report.logic,
        draw: report.draw,
        raster: report.raster,
        frame: report.frame,
      ),
    );
  }

  String _line(
    int animals,
    String run, {
    required MetricSummary logic,
    required MetricSummary draw,
    required MetricSummary raster,
    required MetricSummary frame,
    double? visible,
  }) {
    String f(double v) => v.toStringAsFixed(2);
    return 'MEASURE animals=$animals $run '
        'light=${state.light?.name ?? 'world'} '
        'logic_mean=${f(logic.mean)} logic_p95=${f(logic.p95)} '
        'draw_mean=${f(draw.mean)} draw_p95=${f(draw.p95)} '
        'raster_mean=${f(raster.mean)} raster_p95=${f(raster.p95)} '
        'frame_mean=${f(frame.mean)} frame_p95=${f(frame.p95)} '
        'frame_max=${f(frame.max)}'
        '${visible == null ? '' : ' visible=${f(visible)}'}';
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
