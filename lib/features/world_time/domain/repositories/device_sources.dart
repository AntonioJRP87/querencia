/// The region of the device (spec 009, RF-6).
// ignore: one_member_abstracts
abstract interface class RegionSource {
  /// The country of the device, in capitals (`AR`), or `null` if it has
  /// none. It is read every time: the device can change it (RF-7).
  String? regionCode();
}

/// Where the seed of a new game comes from (spec 009, RF-19).
// ignore: one_member_abstracts
abstract interface class SeedSource {
  /// A new seed of 32 bits, from 0 to `0xFFFFFFFF`.
  int nextSeed();
}
