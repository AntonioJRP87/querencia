import 'package:equatable/equatable.dart';

/// What can happen on the panel that measures the performance of the map.
sealed class MeasurementEvent extends Equatable {
  const MeasurementEvent();

  /// A scene of [animals] animals was chosen (only 1, 10, 20 or 30).
  const factory MeasurementEvent.sceneSelected(int animals) =
      MeasurementSceneSelected;

  /// The player asked to measure the chosen scene.
  const factory MeasurementEvent.started() = MeasurementStarted;

  /// The player asked to stop measuring.
  const factory MeasurementEvent.cancelled() = MeasurementCancelled;

  @override
  List<Object?> get props => const [];
}

/// A scene was chosen.
class MeasurementSceneSelected extends MeasurementEvent {
  /// Creates the event.
  const MeasurementSceneSelected(this.animals);

  /// How many animals the scene has.
  final int animals;

  @override
  List<Object?> get props => [animals];
}

/// The measure was asked for.
class MeasurementStarted extends MeasurementEvent {
  /// Creates the event.
  const MeasurementStarted();
}

/// The measure was cancelled.
class MeasurementCancelled extends MeasurementEvent {
  /// Creates the event.
  const MeasurementCancelled();
}

/// The probe moved on (the bloc sends it to itself).
class MeasurementProbeChanged extends MeasurementEvent {
  /// Creates the event.
  const MeasurementProbeChanged();
}
