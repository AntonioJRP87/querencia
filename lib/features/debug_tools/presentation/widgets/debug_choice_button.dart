import 'package:flutter/material.dart';

/// One option among several in the debug tools: filled when it is the one in
/// use, outlined otherwise.
class DebugChoiceButton extends StatelessWidget {
  /// Creates the button.
  const DebugChoiceButton({
    required this.label,
    required this.onPressed,
    this.selected = false,
    super.key,
  });

  /// What the button says.
  final String label;

  /// Whether this is the option in use.
  final bool selected;

  /// Called when the button is pressed.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => selected
      ? FilledButton(onPressed: onPressed, child: Text(label))
      : OutlinedButton(onPressed: onPressed, child: Text(label));
}
