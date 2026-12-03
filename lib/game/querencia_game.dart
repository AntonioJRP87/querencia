import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/game/components/pulse_component.dart';

/// The game: for now a paper-coloured world with a single animated square in
/// the middle, enough to check that Flame runs inside the app.
///
/// It reads no data and no clock and calls no use case yet; the real game
/// arrives with its features.
class QuerenciaGame extends FlameGame {
  @override
  Color backgroundColor() => AppColors.paper;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // The camera looks at the origin of the world, so the pulse stays in the
    // middle of the screen whatever its size.
    camera.viewfinder.anchor = Anchor.center;
    await world.add(PulseComponent());
  }
}
