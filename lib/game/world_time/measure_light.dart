/// The light of the measure of performance (spec 009, RNF-1, decision D-9):
/// only in the panel of the measure, in dev.
enum MeasureLight {
  /// No light layer and no effects: the base of the measure.
  off,

  /// A forced storm with the light of the night of the season of now: the
  /// worst case, at any hour.
  stormNight,
}
