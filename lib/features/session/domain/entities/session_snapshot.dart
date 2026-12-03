import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_snapshot.freezed.dart';

/// What the game remembers about the player between two sessions.
///
/// [lastPlayedAt] is when the game was last played (null if never) and
/// [hasSavedGame] says whether the player has a saved game.
@freezed
abstract class SessionSnapshot with _$SessionSnapshot {
  /// Creates a snapshot.
  const factory SessionSnapshot({
    required DateTime? lastPlayedAt,
    required bool hasSavedGame,
  }) = _SessionSnapshot;

  const SessionSnapshot._();

  /// The game has never been played and nothing is saved.
  static const empty = SessionSnapshot(lastPlayedAt: null, hasSavedGame: false);
}
