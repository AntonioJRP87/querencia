import 'package:flutter/material.dart';
import 'package:querencia/core/ui/app_spacing.dart';

/// Lays out buttons with the 8 dp separation of the interface (GDD 19.0),
/// both between buttons on a row and between rows when they wrap.
class ButtonGroup extends StatelessWidget {
  /// Creates a group of [children].
  const ButtonGroup({required this.children, super.key});

  /// The buttons of the group.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.buttonGap,
      runSpacing: AppSpacing.buttonGap,
      children: children,
    );
  }
}
