import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/session/domain/entities/dev_time_state.dart';
import 'package:querencia/features/session/domain/entities/session_snapshot.dart';

void main() {
  group('SessionSnapshot', () {
    test('a game never played has no last played time and no saved game', () {
      const snapshot = SessionSnapshot.empty();

      expect(snapshot.lastPlayedAt, isNull);
      expect(snapshot.hasSavedGame, isFalse);
    });

    test('compares by value', () {
      final time = DateTime(2026, 3, 10, 12);

      expect(
        SessionSnapshot(lastPlayedAt: time, hasSavedGame: true),
        SessionSnapshot(lastPlayedAt: time, hasSavedGame: true),
      );
      expect(
        SessionSnapshot(lastPlayedAt: time, hasSavedGame: true),
        isNot(SessionSnapshot(lastPlayedAt: time, hasSavedGame: false)),
      );
      expect(
        SessionSnapshot(lastPlayedAt: time, hasSavedGame: true),
        isNot(const SessionSnapshot(lastPlayedAt: null, hasSavedGame: true)),
      );
    });
  });

  group('DevTimeState', () {
    test('normal time is speed 1 with no offset', () {
      const state = DevTimeState.normal();

      expect(state.speed, 1);
      expect(state.offset, Duration.zero);
    });

    test('compares by value', () {
      expect(
        const DevTimeState(speed: 60, offset: Duration(days: 2)),
        const DevTimeState(speed: 60, offset: Duration(days: 2)),
      );
      expect(
        const DevTimeState(speed: 60, offset: Duration(days: 2)),
        isNot(const DevTimeState(speed: 1440, offset: Duration(days: 2))),
      );
    });
  });
}
