import 'package:equatable/equatable.dart';

/// The saved game of the world (spec 009, RF-19): the seed of its weather
/// and when it was created.
class GameSave extends Equatable {
  /// Creates the save.
  const GameSave({required this.seed, required this.createdAt});

  /// Seed of the weather of the game, of 32 bits.
  final int seed;

  /// When the game was created.
  final DateTime createdAt;

  @override
  List<Object?> get props => [seed, createdAt];
}
