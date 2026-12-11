/// A season of the year. Which one it is depends on the date and on the
/// hemisphere of the player.
enum Season {
  /// Spring.
  spring,

  /// Summer.
  summer,

  /// Autumn.
  autumn,

  /// Winter.
  winter;

  /// The season that the other hemisphere has on the same date: spring and
  /// autumn swap, and so do summer and winter.
  Season get opposite => switch (this) {
    Season.spring => Season.autumn,
    Season.summer => Season.winter,
    Season.autumn => Season.spring,
    Season.winter => Season.summer,
  };
}
