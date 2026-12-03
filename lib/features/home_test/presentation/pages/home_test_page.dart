import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/l10n/app_formatters.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/core/ui/safe_zone.dart';
import 'package:querencia/features/home_test/presentation/bloc/home_test_bloc.dart';
import 'package:querencia/game/querencia_game.dart';

/// The provisional start screen of the app: an animated square of the game
/// next to the game time, when the game was last played and what was
/// recovered when it started.
///
/// It only shows the state of [HomeTestBloc], which must be above it, and
/// holds no game rules. It will be replaced by the first real screen.
class HomeTestPage extends StatelessWidget {
  /// Creates the screen.
  ///
  /// `gameBuilder` replaces the Flame game, which tests do while they do not
  /// want its endless loop. `debugControlsBuilder` adds controls under the
  /// texts; none are added by default.
  const HomeTestPage({this.gameBuilder, this.debugControlsBuilder, super.key});

  /// Builds what is shown instead of the Flame game, if given.
  final WidgetBuilder? gameBuilder;

  /// Builds extra controls for the team under the texts, if given.
  final WidgetBuilder? debugControlsBuilder;

  @override
  Widget build(BuildContext context) {
    final controls = debugControlsBuilder;

    return Scaffold(
      body: SafeZone(
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: gameBuilder?.call(context) ?? const _GameView(),
            ),
            const SizedBox(width: AppSpacing.safeHorizontal),
            Expanded(
              flex: 4,
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _Texts(),
                      if (controls != null) controls(context),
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

class _GameView extends StatefulWidget {
  const _GameView();

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView> {
  // Created once: the texts next to it change every second but the game must
  // not be recreated.
  final QuerenciaGame _game = QuerenciaGame();

  @override
  Widget build(BuildContext context) => GameWidget(game: _game);
}

class _Texts extends StatelessWidget {
  const _Texts();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme;
    final formatters = AppFormatters(Localizations.localeOf(context));

    return BlocBuilder<HomeTestBloc, HomeTestState>(
      builder: (context, state) {
        final previous = state.previousLastPlayedAt;
        final warning = style.bodySmall?.copyWith(color: AppColors.terracotta);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(texts.homeTestTitle, style: style.titleLarge),
            const SizedBox(height: AppSpacing.buttonGap),
            Text(
              texts.homeTestGameTime(formatters.dateTimeWithSeconds(state.now)),
              style: style.bodyMedium,
            ),
            Text(
              previous == null
                  ? texts.homeTestNeverPlayed
                  : texts.homeTestLastPlayed(formatters.dateTime(previous)),
              style: style.bodyMedium,
            ),
            Text(
              texts.homeTestCatchUpSteps(state.steps),
              style: style.bodyMedium,
            ),
            if (state.wasCapped)
              Text(texts.homeTestCatchUpCapped, style: warning),
            if (state.clockWentBack)
              Text(texts.homeTestClockWentBack, style: warning),
          ],
        );
      },
    );
  }
}
