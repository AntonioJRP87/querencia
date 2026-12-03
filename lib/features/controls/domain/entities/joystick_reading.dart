import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';

part 'joystick_reading.freezed.dart';

/// What the joystick says for the position of a finger.
@freezed
abstract class JoystickReading with _$JoystickReading {
  /// Creates a reading.
  const factory JoystickReading({
    /// Where the thumb is drawn, from the centre of the base: the offset of
    /// the finger, stopped at the edge of the base.
    required ScreenPoint thumbOffset,

    /// The direction of the finger on the screen, as a vector of length 1; it
    /// is `(0, 0)` when the finger is on the centre.
    required ScreenPoint direction,

    /// How far the thumb is from the centre, from 0 to 1 (1 is at the edge of
    /// the base).
    required double tilt,
  }) = _JoystickReading;
}
