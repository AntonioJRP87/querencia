/// How the player is moving, apart from where.
///
/// It is a piece of data of its own so that whoever needs it (the energy that
/// running will cost) reads it without knowing the joystick or how the player
/// was asked to move.
enum MovementState {
  /// Not moving.
  idle,

  /// Walking: the joystick is tilted less than the threshold.
  walking,

  /// Running: the joystick is tilted that much or more.
  running,
}
