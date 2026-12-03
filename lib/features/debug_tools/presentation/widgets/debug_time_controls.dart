import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/features/debug_tools/presentation/bloc/debug_menu_bloc.dart';
import 'package:querencia/features/debug_tools/presentation/widgets/debug_choice_button.dart';

/// The controls of the accelerated time: the speed (x1, x60, x1440) and the
/// jump of days.
///
/// The debug menu and the test screen both show it. Each copy reads the same
/// [DebugMenuBloc], which must be above it, so they never disagree. It holds
/// no logic: it only shows the state and sends events.
class DebugTimeControls extends StatelessWidget {
  /// Creates the controls.
  const DebugTimeControls({super.key});

  /// Speeds offered, as multiples of the real time.
  static const List<int> speeds = [1, 60, 1440];

  /// Days offered to skip.
  static const List<int> skipDays = [1, 7, 30];

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme;
    final bloc = context.read<DebugMenuBloc>();

    return BlocBuilder<DebugMenuBloc, DebugMenuState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(texts.debugSpeedLabel, style: style.bodyMedium),
          const SizedBox(height: AppSpacing.buttonGap),
          Wrap(
            spacing: AppSpacing.buttonGap,
            runSpacing: AppSpacing.buttonGap,
            children: [
              for (final speed in speeds)
                DebugChoiceButton(
                  label: texts.debugSpeedValue(speed),
                  selected: state.speed == speed,
                  onPressed: () =>
                      bloc.add(DebugMenuEvent.speedSelected(speed)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.buttonGap),
          Wrap(
            spacing: AppSpacing.buttonGap,
            runSpacing: AppSpacing.buttonGap,
            children: [
              for (final days in skipDays)
                DebugChoiceButton(
                  label: texts.debugSkipDays(days),
                  onPressed: () => bloc.add(DebugMenuEvent.daysSkipped(days)),
                ),
            ],
          ),
          if (state.failed) ...[
            const SizedBox(height: AppSpacing.buttonGap),
            Text(
              texts.errorGenericTitle,
              style: style.bodySmall?.copyWith(color: AppColors.terracotta),
            ),
          ],
        ],
      ),
    );
  }
}
