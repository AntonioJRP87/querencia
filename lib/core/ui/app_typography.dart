import 'package:flutter/material.dart';
import 'package:querencia/core/ui/app_colors.dart';

/// Text styles of the interface (GDD 19.0): a soft serif for titles and a
/// legible sans for everything else.
///
/// The final fonts are chosen by the art team. Until then the system families
/// are used, and changing them means editing only this file.
abstract final class AppTypography {
  /// Family of titles.
  static const String titleFontFamily = 'Georgia';

  /// Families tried when [titleFontFamily] is not available.
  static const List<String> titleFontFamilyFallback = [
    'Noto Serif',
    'Times New Roman',
    'serif',
  ];

  /// Title size in sp.
  static const double titleSize = 20;

  /// Body size in sp.
  static const double bodySize = 14;

  /// Smallest allowed size in sp.
  static const double smallSize = 12;

  /// The text theme: titles 20 sp, body 14 sp and small text 12 sp.
  static const TextTheme textTheme = TextTheme(
    titleLarge: TextStyle(
      fontSize: titleSize,
      fontFamily: titleFontFamily,
      fontFamilyFallback: titleFontFamilyFallback,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    bodyLarge: TextStyle(fontSize: bodySize, color: AppColors.ink),
    bodyMedium: TextStyle(fontSize: bodySize, color: AppColors.ink),
    bodySmall: TextStyle(fontSize: smallSize, color: AppColors.ink),
    labelLarge: TextStyle(
      fontSize: bodySize,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(fontSize: smallSize, color: AppColors.ink),
    labelSmall: TextStyle(fontSize: smallSize, color: AppColors.ink),
  );
}
