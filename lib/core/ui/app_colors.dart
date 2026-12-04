import 'package:flutter/painting.dart';

/// Warm, muted palette of the interface (GDD 19.0): paper, wood, leather and
/// rope tones that do not compete with the world.
///
/// The values are provisional until the art team validates them.
abstract final class AppColors {
  /// Paper background of screens and panels.
  static const Color paper = Color(0xFFF3E9D2);

  /// Light wood, for secondary surfaces.
  static const Color woodLight = Color(0xFFD9BC8C);

  /// Leather, for thin borders and secondary actions.
  static const Color leather = Color(0xFF6B4A2F);

  /// Moss green, for the main action.
  static const Color moss = Color(0xFF5F7348);

  /// Terracotta, for warnings and actions that cannot be undone.
  static const Color terracotta = Color(0xFFB5583A);

  /// Dark brown used for text.
  static const Color ink = Color(0xFF3A2E22);

  /// The gold of the contour of the target of the action (spec 005).
  ///
  /// The style guide (page 4, palette of the four seasons) has no colour
  /// called gold: this is its wheat accent, `#D9B24A`, the only golden
  /// accent of the palette (saturation 66 %, under the 77 % limit).
  static const Color gold = Color(0xFFD9B24A);
}
