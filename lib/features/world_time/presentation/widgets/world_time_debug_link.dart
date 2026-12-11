import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/core/router/route_names.dart';
import 'package:querencia/features/debug_tools/presentation/widgets/debug_choice_button.dart';
import 'package:querencia/features/world_time/presentation/bloc/world_time_debug_bloc.dart';
import 'package:querencia/game/world_time/world_time_debug_target.dart';

export 'package:querencia/game/world_time/world_time_debug_target.dart';

/// The bloc of the world time of the debug menu, if there is one above
/// [context]: only the dev flavor has it (RF-48).
WorldTimeDebugBloc? _debugBlocOf(BuildContext context) {
  try {
    return context.read<WorldTimeDebugBloc>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Gives [game] what the debug menu forces and the hemisphere it shows
/// (spec 009, RF-8 and RF-47): what it has when the map opens, and then
/// every time one of them changes. Without the bloc of the menu (prod) it
/// only shows [child].
class WorldTimeDebugLink extends StatefulWidget {
  /// Creates the link.
  const WorldTimeDebugLink({
    required this.game,
    required this.child,
    super.key,
  });

  /// The game of the map.
  final WorldTimeDebugTarget game;

  /// What is shown: the map.
  final Widget child;

  @override
  State<WorldTimeDebugLink> createState() => _WorldTimeDebugLinkState();
}

class _WorldTimeDebugLinkState extends State<WorldTimeDebugLink> {
  late final WorldTimeDebugBloc? _bloc = _debugBlocOf(context);

  @override
  void initState() {
    super.initState();
    final state = _bloc?.state;
    if (state is WorldTimeDebugReady) _apply(state);
  }

  void _apply(WorldTimeDebugReady state) {
    widget.game
      ..setWorldOverrides(state.overrides)
      ..setHemisphere(state.info.effective);
  }

  bool _changed(WorldTimeDebugState before, WorldTimeDebugState now) {
    if (now is! WorldTimeDebugReady) return false;
    if (before is! WorldTimeDebugReady) return true;
    return before.overrides != now.overrides ||
        before.info.effective != now.info.effective;
  }

  @override
  Widget build(BuildContext context) {
    final bloc = _bloc;
    if (bloc == null) return widget.child;
    return BlocListener<WorldTimeDebugBloc, WorldTimeDebugState>(
      bloc: bloc,
      listenWhen: _changed,
      listener: (context, state) => _apply(state as WorldTimeDebugReady),
      child: widget.child,
    );
  }
}

/// The button «Debug» of the maps: it opens the debug menu above the map,
/// which stays mounted below. Only where the bloc of the menu exists (dev).
class WorldTimeDebugButton extends StatelessWidget {
  /// Creates the button.
  const WorldTimeDebugButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (_debugBlocOf(context) == null) return const SizedBox.shrink();
    return DebugChoiceButton(
      label: AppLocalizations.of(context).mapOpenDebug,
      onPressed: () => unawaited(context.push(RoutePaths.debug)),
    );
  }
}
