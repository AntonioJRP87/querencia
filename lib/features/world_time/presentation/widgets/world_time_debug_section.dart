import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/l10n/app_formatters.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/features/debug_tools/presentation/widgets/debug_choice_button.dart';
import 'package:querencia/features/world_time/domain/entities/hemisphere.dart';
import 'package:querencia/features/world_time/domain/entities/local_date.dart';
import 'package:querencia/features/world_time/domain/entities/season.dart';
import 'package:querencia/features/world_time/domain/entities/weather.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_bloc.dart';
import 'package:querencia/features/world_time/presentation/world_time_texts.dart';

/// The section «World time» of the debug menu (spec 009, RF-45 to RF-47 and
/// RF-49): what the world time is now, the preference of hemisphere and what
/// is forced for what is seen.
///
/// It only shows the state of [WorldTimeDebugBloc], which must be above it,
/// and sends it events: it opens it when it is shown and refreshes it every
/// second while it is, so the phase of the light follows the clock.
class WorldTimeDebugSection extends StatefulWidget {
  /// Creates the section.
  const WorldTimeDebugSection({super.key});

  /// How often the section is refreshed while it is shown.
  static const refreshEvery = Duration(seconds: 1);

  @override
  State<WorldTimeDebugSection> createState() => _WorldTimeDebugSectionState();
}

class _WorldTimeDebugSectionState extends State<WorldTimeDebugSection> {
  late final WorldTimeDebugBloc _bloc = context.read<WorldTimeDebugBloc>();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _bloc.add(const WorldTimeDebugOpened());
    _timer = Timer.periodic(
      WorldTimeDebugSection.refreshEvery,
      (_) => _bloc.add(const WorldTimeDebugRefreshed()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          texts.debugWorldTimeTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.buttonGap),
        BlocBuilder<WorldTimeDebugBloc, WorldTimeDebugState>(
          builder: (context, state) => switch (state) {
            WorldTimeDebugLoading() => const CircularProgressIndicator(),
            final WorldTimeDebugReady ready => _ReadyView(
              state: ready,
              bloc: _bloc,
            ),
          },
        ),
      ],
    );
  }
}

class _ReadyView extends StatelessWidget {
  const _ReadyView({required this.state, required this.bloc});

  final WorldTimeDebugReady state;
  final WorldTimeDebugBloc bloc;

  // Only the time is shown: any day will do.
  static DateTime _atMinute(int minute) =>
      DateTime(2000).add(Duration(minutes: minute));

  static DateTime _dateOf(LocalDate date) =>
      DateTime(date.year, date.month, date.day);

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final names = WorldTimeTexts(texts);
    final formatters = AppFormatters(Localizations.localeOf(context));
    final style = Theme.of(context).textTheme.bodyMedium;
    final info = state.info;
    final conditions = state.conditions;
    final preference = info.preference ?? HemispherePreference.automatic;
    final day = state.todayDay;
    final change = day?.changeMinute;
    final afternoon = day?.afternoon;

    final lines = [
      texts.debugHemisphereLine(
        names.hemisphere(info.effective),
        names.preference(preference),
      ),
      texts.debugRegionLine(
        info.regionCode ?? texts.debugNoRegion,
        state.timeZone,
      ),
      texts.debugSeasonLine(
        formatters.date(_dateOf(conditions.season.first)),
        formatters.date(_dateOf(conditions.season.last)),
        names.season(conditions.season.season),
      ),
      texts.debugSunLine(
        formatters.time(_atMinute(conditions.sunriseMinute)),
        formatters.time(_atMinute(conditions.sunsetMinute)),
      ),
      texts.debugLightPhaseLine(names.phase(conditions.phase)),
      if (day != null) texts.debugWeatherLine(names.weather(day.morning)),
      if (day != null)
        change != null && afternoon != null
            ? texts.debugWeatherChangeLine(
                formatters.time(
                  _dateOf(day.date).add(Duration(minutes: change)),
                ),
                names.weather(afternoon),
              )
            : texts.debugWeatherNoChange,
      if (state.isResolved)
        texts.debugDayResolved
      else
        texts.debugDayNotResolved,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines) Text(line, style: style),
        if (state.failed)
          Text(
            texts.errorGenericTitle,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.terracotta),
          ),
        const SizedBox(height: AppSpacing.buttonGap),
        _Choices(
          children: [
            for (final option in HemispherePreference.values)
              DebugChoiceButton(
                label: names.preference(option),
                selected: option == preference,
                onPressed: () => bloc.add(HemispherePreferenceSelected(option)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.buttonGap),
        Text(texts.debugForceWeather, style: style),
        const SizedBox(height: AppSpacing.buttonGap),
        _Choices(
          children: [
            for (final weather in Weather.values)
              DebugChoiceButton(
                label: names.weather(weather),
                selected: state.overrides.weather == weather,
                onPressed: () => bloc.add(WeatherForced(weather)),
              ),
            DebugChoiceButton(
              label: texts.debugForceNone,
              selected: state.overrides.weather == null,
              onPressed: () => bloc.add(const WeatherForced(null)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.buttonGap),
        Text(texts.debugForceSeason, style: style),
        const SizedBox(height: AppSpacing.buttonGap),
        _Choices(
          children: [
            for (final season in Season.values)
              DebugChoiceButton(
                label: names.season(season),
                selected: state.overrides.season == season,
                onPressed: () => bloc.add(SeasonForced(season)),
              ),
            DebugChoiceButton(
              label: texts.debugForceNone,
              selected: state.overrides.season == null,
              onPressed: () => bloc.add(const SeasonForced(null)),
            ),
          ],
        ),
      ],
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.buttonGap,
    runSpacing: AppSpacing.buttonGap,
    children: children,
  );
}
