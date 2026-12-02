import 'package:equatable/equatable.dart';

/// What the game remembers about the player between two sessions.
class SessionSnapshot extends Equatable {
  /// Creates a snapshot.
  const SessionSnapshot({
    required this.lastPlayedAt,
    required this.hasSavedGame,
  });

  /// The game has never been played and nothing is saved.
  const SessionSnapshot.empty() : lastPlayedAt = null, hasSavedGame = false;

  /// When the game was last played, or null if it never was.
  final DateTime? lastPlayedAt;

  /// Whether the player has a saved game.
  final bool hasSavedGame;

  @override
  List<Object?> get props => [lastPlayedAt, hasSavedGame];
}
