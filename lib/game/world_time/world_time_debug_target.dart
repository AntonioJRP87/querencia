import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/world_overrides.dart';

/// A game whose world time the dev tools can change (spec 009, RF-8 and
/// RF-47).
abstract interface class WorldTimeDebugTarget {
  /// Forces a weather or a season for what is seen.
  void setWorldOverrides(WorldOverrides overrides);

  /// Changes the hemisphere used for what is seen.
  void setHemisphere(Hemisphere hemisphere);
}
