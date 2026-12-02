import 'package:equatable/equatable.dart';

/// The accelerated time of the dev tools, remembered between sessions.
class DevTimeState extends Equatable {
  /// Creates a state with the given [speed] and [offset].
  const DevTimeState({required this.speed, required this.offset});

  /// Normal time: real speed and no offset.
  const DevTimeState.normal() : speed = 1, offset = Duration.zero;

  /// How many times faster than real time the game clock runs.
  final int speed;

  /// Game time minus real time.
  final Duration offset;

  @override
  List<Object?> get props => [speed, offset];
}
