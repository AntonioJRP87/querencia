import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/core/ui/safe_zone.dart';
import 'package:querencia/features/debug_tools/presentation/bloc/debug_menu_bloc.dart';
import 'package:querencia/features/debug_tools/presentation/widgets/debug_choice_button.dart';
import 'package:querencia/features/debug_tools/presentation/widgets/debug_time_controls.dart';
import 'package:querencia/features/settings/domain/entities/app_language.dart';
import 'package:querencia/features/settings/presentation/bloc/locale_bloc.dart';
import 'package:querencia/features/world_time/presentation/widgets/world_time_debug_section.dart';

/// The debug menu of the dev flavor: accelerated time, a simulated absence,
/// the language and the world time (spec 009).
///
/// It only shows the state of [DebugMenuBloc], [LocaleBloc] and
/// `WorldTimeDebugBloc`, which must be above it, and sends them events.
class DebugMenuPage extends StatelessWidget {
  /// Creates the screen.
  const DebugMenuPage({super.key});

  /// Days of absence offered to simulate.
  static const List<int> absenceDays = [1, 3, 7];

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme;
    final bloc = context.read<DebugMenuBloc>();

    return Scaffold(
      body: SafeZone(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The way back stays in place while the rest scrolls.
            Row(
              children: [
                const BackButton(),
                Text(texts.debugMenuTitle, style: style.titleLarge),
              ],
            ),
            const SizedBox(height: AppSpacing.buttonGap),
            Expanded(
              child: SingleChildScrollView(
                child: BlocBuilder<DebugMenuBloc, DebugMenuState>(
                  builder: (context, state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const DebugTimeControls(),
                      const SizedBox(height: AppSpacing.buttonGap),
                      Wrap(
                        spacing: AppSpacing.buttonGap,
                        runSpacing: AppSpacing.buttonGap,
                        children: [
                          for (final days in absenceDays)
                            DebugChoiceButton(
                              label: texts.debugSimulateAbsence(days),
                              onPressed: () => bloc.add(
                                DebugMenuEvent.absenceSimulated(days),
                              ),
                            ),
                        ],
                      ),
                      if (state.absenceSimulated)
                        Text(texts.debugAbsenceDone, style: style.bodyMedium),
                      if (state.failed)
                        Text(
                          texts.errorGenericTitle,
                          style: style.bodySmall?.copyWith(
                            color: AppColors.terracotta,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.buttonGap),
                      const _LanguageChoice(),
                      const SizedBox(height: AppSpacing.buttonGap),
                      const WorldTimeDebugSection(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageChoice extends StatelessWidget {
  const _LanguageChoice();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final bloc = context.read<DebugMenuBloc>();
    final names = {
      AppLanguage.es: texts.languageSpanish,
      AppLanguage.en: texts.languageEnglish,
    };

    return BlocBuilder<LocaleBloc, LocaleState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            texts.debugLanguageLabel,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.buttonGap),
          Wrap(
            spacing: AppSpacing.buttonGap,
            runSpacing: AppSpacing.buttonGap,
            children: [
              for (final language in AppLanguage.values)
                DebugChoiceButton(
                  label: names[language]!,
                  selected: state.locale.languageCode == language.code,
                  onPressed: () =>
                      bloc.add(DebugMenuEvent.languageSelected(language)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
