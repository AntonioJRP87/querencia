import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/ui/app_spacing.dart';
import 'package:querencia/core/ui/safe_zone.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/presentation/bloc/controls_test_bloc.dart';
import 'package:querencia/features/controls/presentation/widgets/controls_game_view.dart';
import 'package:querencia/features/controls/presentation/widgets/joystick_side_switch.dart';
import 'package:querencia/features/map/presentation/widgets/map_error_view.dart';
import 'package:querencia/features/world_time/presentation/widgets/world_time_debug_link.dart';

/// Builds what is shown for a valid [setup]: the game, unless a test says
/// otherwise.
typedef ControlsGameBuilder =
    Widget Function(
      BuildContext context,
      ControlsSetup setup,
      JoystickSide side,
    );

/// The screen of the big map with the controls: the loading, the game with
/// the switch of the joystick side, or the error. It only shows the state of
/// [ControlsTestBloc], which must be above it, and holds no game rules.
class ControlsTestPage extends StatelessWidget {
  /// Creates the screen.
  ///
  /// `gameBuilder` replaces the Flame game, which tests do while they do not
  /// want its endless loop. [showTechnicalDetails] lists the issues of
  /// invalid data (the dev flavor). The game writes what it finds with
  /// [logger].
  const ControlsTestPage({
    this.showTechnicalDetails = false,
    this.gameBuilder,
    this.logger,
    super.key,
  });

  /// Whether the error screen lists the technical details.
  final bool showTechnicalDetails;

  /// Builds what is shown instead of the Flame game, if given.
  final ControlsGameBuilder? gameBuilder;

  /// Where the game writes what it finds, if anywhere.
  final AppLogger? logger;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ControlsTestBloc, ControlsTestState>(
      builder: (context, state) => switch (state) {
        ControlsTestLoading(:final slow) => _LoadingView(slow: slow),
        ControlsTestReady(
          :final setup,
          :final side,
          :final art,
          :final scene,
          :final hens,
          :final worldTime,
        ) =>
          _ReadyView(
            side: side,
            child:
                gameBuilder?.call(context, setup, side) ??
                ControlsGameView(
                  setup: setup,
                  side: side,
                  logger: logger,
                  art: art,
                  scene: scene,
                  hens: hens,
                  worldTime: worldTime,
                  onHensChanged: (count) => context
                      .read<ControlsTestBloc>()
                      .add(ControlsTestEvent.henCountChanged(count)),
                ),
          ),
        ControlsTestFailed(:final failure) => MapErrorView(
          failure: failure,
          showTechnicalDetails: showTechnicalDetails,
        ),
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.slow});

  /// Whether it has taken longer than it should: it says so.
  final bool slow;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);

    return Scaffold(
      body: SafeZone(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.buttonGap),
                Text(
                  texts.mapTestLoading,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (slow)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.buttonGap),
                    child: Text(
                      texts.artLoadingSlow(
                        ControlsTestBloc.defaultSlowLoad.inSeconds,
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadyView extends StatelessWidget {
  const _ReadyView({required this.side, required this.child});

  final JoystickSide side;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: child),
          SafeZone(
            child: Stack(
              children: [
                const Align(
                  alignment: Alignment.topLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BackButton(),
                      SizedBox(width: AppSpacing.buttonGap),
                      WorldTimeDebugButton(),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: JoystickSideSwitch(
                    side: side,
                    onChanged: (value) => context.read<ControlsTestBloc>().add(
                      ControlsTestEvent.sideChanged(value),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
