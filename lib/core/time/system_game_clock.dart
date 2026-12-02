import 'package:querencia/core/time/game_clock.dart';

/// [GameClock] backed by the local time of the device.
///
/// This is the only place of the app that calls `DateTime.now()`.
class SystemGameClock implements GameClock {
  @override
  DateTime now() => DateTime.now();
}
