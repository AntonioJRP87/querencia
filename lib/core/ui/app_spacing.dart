/// Measures shared by every screen (GDD 19.0), in logical pixels (dp).
abstract final class AppSpacing {
  /// Free space on the left and right of the screen (cameras and notches).
  static const double safeHorizontal = 32;

  /// Free space above and below.
  static const double safeVertical = 8;

  /// Minimum size of anything the player can touch.
  static const double minTapSize = 48;

  /// Space between two buttons.
  static const double buttonGap = 8;
}
