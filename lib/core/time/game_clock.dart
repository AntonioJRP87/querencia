/// The single source of the game time.
///
/// Nothing else in the app reads the system time, so tests can replace the
/// clock with a fake and the dev tools can speed it up.
// A named single-method contract: everything that reads the time depends on it.
// ignore: one_member_abstracts
abstract interface class GameClock {
  /// The current game time, in the local time of the device.
  DateTime now();
}
