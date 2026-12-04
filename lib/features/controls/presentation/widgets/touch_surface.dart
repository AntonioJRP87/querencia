import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:querencia/game/controls/controls_game.dart';

/// Gives the fingers that touch its [child] to the [game] of the controls.
///
/// Flame's own gestures do not tell a short tap from a hold the way the game
/// needs (200 ms and 8 dp), so the raw pointers are handed to it, with the
/// number of each finger and the position on the canvas. The surface has to
/// fill the same area as the game, so that the positions are the ones of its
/// canvas.
class TouchSurface extends StatelessWidget {
  /// Creates a surface that gives its fingers to [game].
  const TouchSurface({required this.game, required this.child, super.key});

  /// The game that gets the fingers.
  final ControlsGame game;

  /// What is under the fingers, which is the game.
  final Widget child;

  Vector2 _canvas(Offset position) => Vector2(position.dx, position.dy);

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) =>
          game.pointerDown(event.pointer, _canvas(event.localPosition)),
      onPointerMove: (event) =>
          game.pointerMove(event.pointer, _canvas(event.localPosition)),
      onPointerUp: (event) => game.pointerUp(event.pointer),
      onPointerCancel: (_) => game.pointerCancel(),
      child: child,
    );
  }
}
