import 'dart:math';

import 'package:querencia/features/world_time/domain/repositories/device_sources.dart';

/// The seeds of new games, from a secure random (spec 009, RF-19). Only used
/// when a game is created.
class SecureSeedSource implements SeedSource {
  /// Creates the source with [random] or, by default, a secure one.
  SecureSeedSource({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  @override
  int nextSeed() => _random.nextInt(1 << 32);
}
