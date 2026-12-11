import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';

/// Works out the hemisphere the game uses from what the player chose and the
/// region of the device.
class HemisphereResolver {
  /// Creates the resolver.
  const HemisphereResolver();

  /// The hemisphere for [preference].
  ///
  /// North and South are kept as they are. Automatic is the south only if
  /// [regionCode] (the country of the device, such as `AR`) is in
  /// [southCountries]; any other region, or none, is the north. The region is
  /// compared without case or surrounding spaces; the list must be in capital
  /// letters.
  Hemisphere resolve({
    required HemispherePreference preference,
    required String? regionCode,
    required Set<String> southCountries,
  }) {
    switch (preference) {
      case HemispherePreference.north:
        return Hemisphere.north;
      case HemispherePreference.south:
        return Hemisphere.south;
      case HemispherePreference.automatic:
        final region = regionCode?.trim().toUpperCase();
        if (region == null || region.isEmpty) return Hemisphere.north;
        return southCountries.contains(region)
            ? Hemisphere.south
            : Hemisphere.north;
    }
  }
}
