import 'package:flutter/material.dart';
import 'package:querencia/core/ui/app_spacing.dart';

/// Keeps its [child] inside the safe zone of every screen (GDD 19.0): at
/// least 32 dp free on the left and right and 8 dp above and below.
///
/// A bigger system inset, such as a camera notch, wins over those minimums.
class SafeZone extends StatelessWidget {
  /// Creates a safe zone around [child].
  const SafeZone({required this.child, super.key});

  /// The content kept inside the safe zone.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.symmetric(
        horizontal: AppSpacing.safeHorizontal,
        vertical: AppSpacing.safeVertical,
      ),
      child: child,
    );
  }
}
