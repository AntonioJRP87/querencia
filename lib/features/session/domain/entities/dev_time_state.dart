import 'package:freezed_annotation/freezed_annotation.dart';

part 'dev_time_state.freezed.dart';

/// The accelerated time of the dev tools, remembered between sessions.
///
/// [speed] is how many times faster than real time the game clock runs and
/// [offset] is the game time minus the real time.
@freezed
abstract class DevTimeState with _$DevTimeState {
  /// Creates a state with the given [speed] and [offset].
  const factory DevTimeState({
    required int speed,
    required Duration offset,
  }) = _DevTimeState;

  const DevTimeState._();

  /// Normal time: real speed and no offset.
  static const normal = DevTimeState(speed: 1, offset: Duration.zero);
}
