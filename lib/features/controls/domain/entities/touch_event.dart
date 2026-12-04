import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';

part 'touch_event.freezed.dart';

/// What the touch classifier says about a finger.
///
/// Positions are in logical pixels of the canvas. An `offset` is how far the
/// finger is from the origin of the joystick: the point of the canvas where
/// the finger went down.
@freezed
sealed class TouchEvent with _$TouchEvent {
  /// The finger has been held or dragged: the joystick appears with its
  /// centre at [origin], and the finger is at [offset] from it.
  const factory TouchEvent.joystickShown({
    required ScreenPoint origin,
    required ScreenPoint offset,
  }) = JoystickShown;

  /// The finger that is the joystick moved: it is now at [offset] from the
  /// origin.
  const factory TouchEvent.joystickMoved({required ScreenPoint offset}) =
      JoystickMoved;

  /// The finger that was the joystick was lifted, or the touch was cancelled.
  const factory TouchEvent.joystickReleased() = JoystickReleased;

  /// A short tap at [position]: the player wants to go there.
  const factory TouchEvent.shortTap({required ScreenPoint position}) = ShortTap;

  /// A finger went down inside the hole of the action button: it is interface,
  /// never ground (no route, no joystick).
  const factory TouchEvent.interfaceDown({
    required int id,
    required ScreenPoint position,
  }) = InterfaceDown;

  /// A finger of the interface moved to [position].
  const factory TouchEvent.interfaceMoved({
    required int id,
    required ScreenPoint position,
  }) = InterfaceMoved;

  /// A finger of the interface was lifted, where it last was.
  const factory TouchEvent.interfaceUp({
    required int id,
    required ScreenPoint position,
  }) = InterfaceUp;

  /// The touch is not for the controls: another finger while one is in use, a
  /// long or dragged touch outside the zone of the joystick, or a finger that
  /// the classifier does not know.
  const factory TouchEvent.ignored() = TouchIgnored;
}
