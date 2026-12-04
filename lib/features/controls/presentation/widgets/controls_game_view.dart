import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:querencia/core/errors/app_logger.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/features/controls/domain/entities/controls_setup.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/presentation/l10n_action_text_catalog.dart';
import 'package:querencia/features/controls/presentation/widgets/touch_surface.dart';
import 'package:querencia/game/controls/controls_game.dart';

/// Makes the game of the controls for [setup], with the joystick on [side].
/// Tests give their own, with the bundle of the maps that they have.
typedef ControlsGameFactory =
    ControlsGame Function(ControlsSetup setup, JoystickSide side);

/// The Flame game of the controls under the surface that gives it the fingers.
///
/// The game is made once and is not made again when the screen is rebuilt; a
/// change of [side] is given to the game that is already running.
class ControlsGameView extends StatefulWidget {
  /// Creates the view of the game for [setup].
  ///
  /// Whatever the game finds that is not as it should be is written with
  /// [logger]. [createGame] replaces the way the game is made, for tests.
  const ControlsGameView({
    required this.setup,
    required this.side,
    this.logger,
    this.createGame,
    super.key,
  });

  /// The map and the rules of the game.
  final ControlsSetup setup;

  /// The side of the screen where the joystick is.
  final JoystickSide side;

  /// Where the game writes what it finds, if anywhere.
  final AppLogger? logger;

  /// Replaces the way that the game is made, if given.
  final ControlsGameFactory? createGame;

  @override
  State<ControlsGameView> createState() => _ControlsGameViewState();
}

class _ControlsGameViewState extends State<ControlsGameView> {
  // Made once, so the game is not loaded again when the screen rebuilds.
  late final ControlsGame _game =
      widget.createGame?.call(widget.setup, widget.side) ??
      ControlsGame(
        setup: widget.setup,
        joystickSide: widget.side,
        logger: widget.logger,
      );

  @override
  void didUpdateWidget(ControlsGameView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.side != widget.side) _game.joystickSide = widget.side;
  }

  Map<String, String>? _texts;

  @override
  Widget build(BuildContext context) {
    // The texts of the button come translated; a change of language rebuilds
    // this (the localizations are an inherited widget) and the button shows
    // the new ones at once.
    final texts = L10nActionTextCatalog.textsOf(AppLocalizations.of(context));
    if (!mapEquals(texts, _texts)) {
      _texts = texts;
      _game.actionTexts = texts;
    }
    return TouchSurface(
      game: _game,
      child: GameWidget(game: _game),
    );
  }
}
