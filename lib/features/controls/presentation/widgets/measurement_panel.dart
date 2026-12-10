import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_bloc.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_event.dart';
import 'package:querencia/features/controls/presentation/bloc/measurement_state.dart';

/// The panel of the dev flavor that measures the big map (spec 008, RF-24 to
/// RF-27): the scene of 1, 10, 20 or 30 animals, the button that measures and
/// cancels, how far the measure is and what it came to. It only shows the
/// state of [MeasurementBloc], which must be above it.
class MeasurementPanel extends StatelessWidget {
  /// Creates the panel.
  const MeasurementPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final style = Theme.of(
      context,
    ).textTheme.labelMedium?.copyWith(color: AppColors.paper);

    // The chips need a Material, and the view may be shown without a Scaffold.
    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.ink.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: BlocBuilder<MeasurementBloc, MeasurementState>(
            builder: (context, state) {
              final bloc = context.read<MeasurementBloc>();
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Wrap(
                    spacing: 4,
                    children: [
                      for (final animals in MeasurementBloc.scenes)
                        ChoiceChip(
                          label: Text('$animals'),
                          selected: state.animals == animals,
                          onSelected: state.busy
                              ? null
                              : (_) => bloc.add(
                                  MeasurementEvent.sceneSelected(animals),
                                ),
                        ),
                    ],
                  ),
                  if (_message(texts, state) case final message?)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(message, style: style),
                    ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.paper,
                    ),
                    onPressed: () => bloc.add(
                      state.busy
                          ? const MeasurementEvent.cancelled()
                          : const MeasurementEvent.started(),
                    ),
                    child: Text(
                      state.busy ? texts.measureCancel : texts.measureStart,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String? _message(AppLocalizations texts, MeasurementState state) =>
      switch (state) {
        MeasurementIdle() => null,
        MeasurementWarming(
          :final repetition,
          :final repetitions,
          :final secondsLeft,
        ) =>
          texts.measureWarming(repetition, repetitions, secondsLeft),
        MeasurementCapturing(
          :final repetition,
          :final repetitions,
          :final secondsLeft,
        ) =>
          texts.measureCapturing(repetition, repetitions, secondsLeft),
        MeasurementDone(:final animals, :final report) => texts.measureResult(
          animals,
          report.draw.mean.toStringAsFixed(1),
          report.frame.p95.toStringAsFixed(1),
          report.logic.mean.toStringAsFixed(1),
        ),
      };
}
