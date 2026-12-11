/// The half of the Earth whose seasons the game follows.
enum Hemisphere {
  /// North: the seasons of the dates in the design document.
  north,

  /// South: the seasons are the opposite ones on the same dates.
  south,
}

/// What the player chose for the hemisphere.
enum HemispherePreference {
  /// Worked out from the region of the device (the default).
  automatic,

  /// Always the north.
  north,

  /// Always the south.
  south,
}
