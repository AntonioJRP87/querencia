import 'package:flutter/material.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/core/ui/app_typography.dart';

/// The base visual theme of the game.
abstract final class AppTheme {
  /// Light theme with the warm palette, the GDD text sizes and buttons of at
  /// least 48 x 48 dp with a thin leather border.
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: AppColors.moss,
      onPrimary: AppColors.paper,
      secondary: AppColors.leather,
      onSecondary: AppColors.paper,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
      error: AppColors.terracotta,
      onError: AppColors.paper,
    ),
    scaffoldBackgroundColor: AppColors.paper,
    textTheme: AppTypography.textTheme,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    filledButtonTheme: FilledButtonThemeData(
      style: _button(
        background: AppColors.moss,
        foreground: AppColors.paper,
        border: AppColors.leather,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: _button(
        background: AppColors.woodLight,
        foreground: AppColors.ink,
        border: AppColors.leather,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _button(foreground: AppColors.ink, border: AppColors.leather),
    ),
    textButtonTheme: TextButtonThemeData(
      style: _button(foreground: AppColors.leather),
    ),
  );

  static ButtonStyle _button({
    required Color foreground,
    Color? background,
    Color? border,
  }) {
    return ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(
        Size(AppSpacing.minTapSize, AppSpacing.minTapSize),
      ),
      foregroundColor: WidgetStatePropertyAll(foreground),
      backgroundColor: background == null
          ? null
          : WidgetStatePropertyAll(background),
      side: border == null
          ? null
          : WidgetStatePropertyAll(BorderSide(color: border)),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      textStyle: WidgetStatePropertyAll(AppTypography.textTheme.labelLarge),
    );
  }
}
