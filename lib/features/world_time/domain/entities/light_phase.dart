/// The part of the day, as the light shows it.
enum LightPhase {
  /// Night: from the end of dusk to the start of dawn.
  night,

  /// Dawn: the transition from night to day around the hour of sunrise.
  dawn,

  /// Day: from the end of dawn to the start of dusk.
  day,

  /// Dusk: the transition from day to night around the hour of sunset.
  dusk,
}
