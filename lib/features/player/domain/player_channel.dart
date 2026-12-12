import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';
import 'package:querencia/features/player/domain/services/player_animation_state.dart';

/// What a request for an animation of the player gives back (spec 010,
/// RF-18): when it starts and when it ends.
class PlayerAnimationTicket {
  const PlayerAnimationTicket._(this.started, this.finished);

  /// True when the animation starts; false if it ended before starting
  /// (another request took its place or its art failed).
  final Future<bool> started;

  /// Why the animation ended: completed, interrupted or failed.
  final Future<FinishReason> finished;
}

/// Makes a [PlayerAnimationTicket] and completes it, once each, from the
/// events of `PlayerAnimationState`.
class PlayerAnimationTicketController {
  /// Creates the controller with its [ticket] still open.
  PlayerAnimationTicketController();

  final Completer<bool> _started = Completer<bool>();
  final Completer<FinishReason> _finished = Completer<FinishReason>();

  /// The ticket to hand to whoever asked.
  late final PlayerAnimationTicket ticket = PlayerAnimationTicket._(
    _started.future,
    _finished.future,
  );

  /// The animation started.
  void markStarted() {
    if (!_started.isCompleted) _started.complete(true);
  }

  /// The animation ended for [reason]. If it had not started, it never will.
  void markFinished(FinishReason reason) {
    if (!_started.isCompleted) _started.complete(false);
    if (!_finished.isCompleted) _finished.complete(reason);
  }
}

/// The player of the open map, as the use cases see it. The player of the
/// game implements it; nothing else talks to it (spec 010, D-7).
abstract interface class PlayerHandle {
  /// The catalog the player was made with.
  PlayerCatalog get catalog;

  /// Plays [animation] towards [facing] (or where the player looks), with
  /// [tool] in the hand. The tool has already been checked.
  PlayerAnimationTicket play(
    PlayerAnimation animation, {
    AnimalFacing? facing,
    String? tool,
  });

  /// Changes to [look]. If its art fails, the old look stays and the failure
  /// names the layer (RF-23).
  Future<Either<Failure, Unit>> changeLook(PlayerLook look);

  /// Switches walking without energy on or off (RF-19, RF-24).
  void setTired({required bool tired});
}

/// The way from the use cases to the player of the open map. There is one
/// player at most: the last one attached.
class PlayerChannel {
  PlayerHandle? _current;

  /// The player of the open map, or null if no map with the player is open.
  PlayerHandle? get current => _current;

  /// The map with [player] has opened.
  // A method, not a setter: it pairs with [detach].
  // ignore: use_setters_to_change_properties
  void attach(PlayerHandle player) => _current = player;

  /// The map with [player] has closed. Only the current player can leave.
  void detach(PlayerHandle player) {
    if (identical(_current, player)) _current = null;
  }
}
