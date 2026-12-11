/// The weather of the world at a moment.
///
/// The order matters: the weather of a day is drawn by adding up the
/// probabilities in this order.
enum Weather {
  /// Sunny: no effect, the light is not dimmed.
  sunny,

  /// Cloudy: no effect, only the light is dimmed.
  cloudy,

  /// Rain.
  rain,

  /// Storm: heavy rain with flashes of light.
  storm,

  /// Snow: only in winter.
  snow,

  /// Fog.
  fog;

  /// Whether this weather waters the garden: rain or storm.
  bool get isRain => this == Weather.rain || this == Weather.storm;
}
