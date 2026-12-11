/// The source of chance of the weather of a day (spec 009, plan 4.1).
///
/// It is the game's own, so that the weather is the same on Android, iOS
/// and in the tests (RNF-3): the state comes from the seed of the game and
/// the number of the day mixed with splitmix32, and each number is drawn
/// with mulberry32. Only for native platforms: the products fit in an int
/// of 64 bits, of which the 32 low bits are kept.
class WeatherRandom {
  /// Creates the source of the day [dayNumber] of the game of [seed]; of
  /// both, only the 32 low bits count.
  WeatherRandom({required int seed, required int dayNumber})
    : _state = _mix((seed & _mask) ^ _mix(dayNumber & _mask));

  static const _mask = 0xFFFFFFFF;
  static const _twoTo32 = 4294967296.0;

  int _state;

  /// The next number, from 0 (included) to 1 (not included).
  double nextDouble() {
    _state = (_state + 0x6D2B79F5) & _mask;
    var t = _state;
    t = ((t ^ (t >> 15)) * (t | 1)) & _mask;
    t = (t ^ (t + (((t ^ (t >> 7)) * (t | 61)) & _mask))) & _mask;
    return ((t ^ (t >> 14)) & _mask) / _twoTo32;
  }

  static int _mix(int value) {
    var x = (value + 0x9E3779B9) & _mask;
    x = ((x ^ (x >> 16)) * 0x85EBCA6B) & _mask;
    x = ((x ^ (x >> 13)) * 0xC2B2AE35) & _mask;
    return x ^ (x >> 16);
  }
}
