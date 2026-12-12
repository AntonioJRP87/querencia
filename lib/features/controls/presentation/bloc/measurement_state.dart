import 'package:equatable/equatable.dart';
import 'package:querencia/game/measure/frame_probe.dart';
import 'package:querencia/game/world_time/measure_light.dart';

/// What the measuring panel shows.
sealed class MeasurementState extends Equatable {
  const MeasurementState({required this.animals, this.light});

  /// Nothing is measured; the scene of [animals] animals is chosen.
  const factory MeasurementState.idle({
    required int animals,
    MeasureLight? light,
  }) = MeasurementIdle;

  /// The game warms up before the repetition [repetition] of [repetitions].
  const factory MeasurementState.warming({
    required int animals,
    required int repetition,
    required int repetitions,
    required int secondsLeft,
    MeasureLight? light,
  }) = MeasurementWarming;

  /// The game is measured in the repetition [repetition] of [repetitions].
  const factory MeasurementState.capturing({
    required int animals,
    required int repetition,
    required int repetitions,
    required int secondsLeft,
    MeasureLight? light,
  }) = MeasurementCapturing;

  /// Every repetition is done and [report] says what they came to.
  const factory MeasurementState.done({
    required int animals,
    required ProbeReport report,
    MeasureLight? light,
  }) = MeasurementDone;

  /// How many animals the scene has.
  final int animals;

  /// The light of the measure (spec 009, RNF-1, D-9); `null` is the world
  /// as it is at the hour.
  final MeasureLight? light;

  /// Whether a measure is running.
  bool get busy => this is MeasurementWarming || this is MeasurementCapturing;

  @override
  List<Object?> get props => [animals, light];
}

/// Nothing is measured.
class MeasurementIdle extends MeasurementState {
  /// Creates the state.
  const MeasurementIdle({required super.animals, super.light});
}

/// The game warms up.
class MeasurementWarming extends MeasurementState {
  /// Creates the state.
  const MeasurementWarming({
    required super.animals,
    required this.repetition,
    required this.repetitions,
    required this.secondsLeft,
    super.light,
  });

  /// The repetition that runs, from 1.
  final int repetition;

  /// How many repetitions there are.
  final int repetitions;

  /// Whole seconds left of the warm-up.
  final int secondsLeft;

  @override
  List<Object?> get props => [
    ...super.props,
    repetition,
    repetitions,
    secondsLeft,
  ];
}

/// The game is measured.
class MeasurementCapturing extends MeasurementState {
  /// Creates the state.
  const MeasurementCapturing({
    required super.animals,
    required this.repetition,
    required this.repetitions,
    required this.secondsLeft,
    super.light,
  });

  /// The repetition that runs, from 1.
  final int repetition;

  /// How many repetitions there are.
  final int repetitions;

  /// Whole seconds left of the capture.
  final int secondsLeft;

  @override
  List<Object?> get props => [
    ...super.props,
    repetition,
    repetitions,
    secondsLeft,
  ];
}

/// The measure is done.
class MeasurementDone extends MeasurementState {
  /// Creates the state.
  const MeasurementDone({
    required super.animals,
    required this.report,
    super.light,
  });

  /// What the repetitions came to.
  final ProbeReport report;

  @override
  List<Object?> get props => [...super.props, report];
}
