import 'package:flutter/material.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';

/// The control that puts the joystick on the left or on the right of the
/// screen. Each side is a target of at least 48 × 48 dp.
class JoystickSideSwitch extends StatelessWidget {
  /// Creates the switch, with [side] chosen, calling [onChanged] with the one
  /// that is tapped.
  const JoystickSideSwitch({
    required this.side,
    required this.onChanged,
    super.key,
  });

  /// The side that is chosen now.
  final JoystickSide side;

  /// Called with the side that the player chooses.
  final ValueChanged<JoystickSide> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          texts.joystickSideLabel,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        SegmentedButton<JoystickSide>(
          showSelectedIcon: false,
          style: const ButtonStyle(
            minimumSize: WidgetStatePropertyAll(
              Size(AppSpacing.minTapSize, AppSpacing.minTapSize),
            ),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
          segments: [
            ButtonSegment(
              value: JoystickSide.left,
              label: Text(texts.joystickSideLeft),
            ),
            ButtonSegment(
              value: JoystickSide.right,
              label: Text(texts.joystickSideRight),
            ),
          ],
          selected: {side},
          onSelectionChanged: (selection) => onChanged(selection.single),
        ),
      ],
    );
  }
}
