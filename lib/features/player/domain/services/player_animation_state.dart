import 'package:equatable/equatable.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';

/// How the player moves in a frame, as the game sees it: rest, walk or run
/// (chosen as for the animals of spec 008), how fast to play it and where it
/// faces.
class PlayerMovement extends Equatable {
  /// Creates the movement.
  const PlayerMovement({
    required this.animation,
    required this.playback,
    required this.facing,
  });

  /// [PlayerAnimation.idle], [PlayerAnimation.walk] or [PlayerAnimation.run].
  final PlayerAnimation animation;

  /// Speed of the playback, as a fraction of the normal one.
  final double playback;

  /// Where the player faces.
  final AnimalFacing facing;

  /// Whether the player is moving.
  bool get isMoving => animation != PlayerAnimation.idle;

  @override
  List<Object?> get props => [animation, playback, facing];
}

/// Why an animation asked for stopped.
enum FinishReason {
  /// It was played to the end.
  completed,

  /// The player moved, or another one took its place.
  interrupted,

  /// Its art could not be loaded.
  failed,
}

/// Something that happened to an animation asked for.
sealed class PlayerAnimationEvent extends Equatable {
  const PlayerAnimationEvent(this.ticket);

  /// The number that [PlayerAnimationState.request] gave it.
  final int ticket;
}

/// The animation asked for started, on its first frame.
class AnimationStarted extends PlayerAnimationEvent {
  /// Creates the event.
  const AnimationStarted(super.ticket);

  @override
  List<Object?> get props => [ticket];
}

/// The animation asked for stopped, for [reason].
class AnimationFinished extends PlayerAnimationEvent {
  /// Creates the event.
  const AnimationFinished(super.ticket, this.reason);

  /// Why it stopped.
  final FinishReason reason;

  @override
  List<Object?> get props => [ticket, reason];
}

/// Which animation the player plays, in which direction and on which frame
/// (spec 010, RF-16, RF-18, RF-19, RF-26).
///
/// - While nothing is asked for, it plays the movement that the game gives,
///   with walking without energy in place of walking while [advance] is told
///   so.
/// - An animation asked for with [request] waits until its art is ready
///   ([markReady]) and the player goes on as it was; then it starts on its
///   first frame. One played once goes back to rest, in the same direction,
///   when it ends; a loop (sleeping) goes on. Moving interrupts it.
/// - The time comes as the time of each frame: it reads no clock. It is the
///   same frame for every layer, because the game draws them as one image.
class PlayerAnimationState {
  /// Creates the state with the durations and loops of the catalog.
  PlayerAnimationState(this._catalog);

  final PlayerCatalog _catalog;

  /// A frame that is this close to the next counts as the next one, so that
  /// steps of 1/12 s in whole microseconds add up to whole frames.
  static const double _epsilon = 1e-4;

  PlayerAnimation _animation = PlayerAnimation.idle;
  AnimalFacing _facing = AnimalFacing.s;
  double _position = 0;
  int _frame = 0;
  bool _paused = false;
  bool _keepFacing = false;

  int _nextTicket = 0;
  _Asked? _pending;
  _Asked? _playing;
  final List<PlayerAnimationEvent> _events = [];

  /// The animation that is playing.
  PlayerAnimation get animation => _animation;

  /// Where the player faces.
  AnimalFacing get facing => _facing;

  /// The frame that the animation is on.
  int get frame => _frame;

  /// Whether nothing moves.
  bool get isPaused => _paused;

  /// Whether an animation asked for is waiting or playing.
  bool get isAsked => _pending != null || _playing != null;

  /// Asks for [animation], facing [facing] or where the player faces now, and
  /// gives the number that its events will carry. One that was waiting is
  /// given up.
  int request(PlayerAnimation animation, {AnimalFacing? facing}) {
    final waiting = _pending;
    if (waiting != null) {
      _events.add(AnimationFinished(waiting.ticket, FinishReason.interrupted));
    }
    final ticket = _nextTicket++;
    _pending = _Asked(ticket, animation, facing ?? _facing);
    return ticket;
  }

  /// The art of the animation [ticket] is ready: it starts now, and one that
  /// was playing stops.
  void markReady(int ticket) {
    final asked = _pending;
    if (asked == null || asked.ticket != ticket) return;
    _pending = null;
    final playing = _playing;
    if (playing != null) {
      _events.add(AnimationFinished(playing.ticket, FinishReason.interrupted));
    }
    _playing = asked;
    _start(asked.animation, asked.facing);
    _events.add(AnimationStarted(ticket));
  }

  /// The art of the animation [ticket] could not be loaded: it is given up
  /// and the player goes on as it was.
  void markFailed(int ticket) {
    final asked = _pending;
    if (asked == null || asked.ticket != ticket) return;
    _pending = null;
    _events.add(AnimationFinished(ticket, FinishReason.failed));
  }

  /// Advances by [elapsed], with the player moving as [movement] says and
  /// without energy if [tired].
  void advance(
    Duration elapsed, {
    required PlayerMovement movement,
    required bool tired,
  }) {
    if (_paused) return;
    if (movement.isMoving) _giveUpAsked();

    final playing = _playing;
    if (playing != null) {
      _forward(elapsed, 1);
      final frames = _framesOf(_animation);
      if (!_loops(_animation) && _position + _epsilon >= frames) {
        _playing = null;
        _events.add(AnimationFinished(playing.ticket, FinishReason.completed));
        _start(PlayerAnimation.idle, _facing);
        _keepFacing = true;
      }
      _frame = _frameAt(_position, _framesOf(_animation));
      return;
    }

    final wanted = tired && movement.animation == PlayerAnimation.walk
        ? PlayerAnimation.walkTired
        : movement.animation;
    if (wanted != _animation) _start(wanted, movement.facing);
    // After an animation asked for, the player stays facing where it was
    // asked to until it moves again.
    if (movement.isMoving) _keepFacing = false;
    if (!_keepFacing) _facing = movement.facing;
    _forward(elapsed, movement.playback);
    _frame = _frameAt(_position, _framesOf(_animation));
  }

  /// Stops everything where it is.
  void pause() => _paused = true;

  /// Goes on from where it was.
  void resume() => _paused = false;

  /// The events since the last call, in order.
  List<PlayerAnimationEvent> takeEvents() {
    final events = List.of(_events);
    _events.clear();
    return events;
  }

  void _giveUpAsked() {
    for (final asked in [_pending, _playing]) {
      if (asked != null) {
        _events.add(AnimationFinished(asked.ticket, FinishReason.interrupted));
      }
    }
    _pending = null;
    _playing = null;
  }

  void _start(PlayerAnimation animation, AnimalFacing facing) {
    _animation = animation;
    _facing = facing;
    _position = 0;
    _frame = 0;
  }

  void _forward(Duration elapsed, double playback) {
    if (elapsed <= Duration.zero) return;
    final speed = playback.isFinite && playback >= 0 ? playback : 1;
    _position +=
        elapsed.inMicroseconds /
        Duration.microsecondsPerSecond *
        _catalog.fps *
        speed;
    if (_loops(_animation)) _position %= _framesOf(_animation);
  }

  int _frameAt(double position, int frames) =>
      ((position + _epsilon).floor() % frames).clamp(0, frames - 1);

  PlayerAnimationSpec _specOf(PlayerAnimation animation) {
    final spec = _catalog.specOf(animation);
    if (spec == null) {
      throw StateError('The catalog has no ${animation.wire}.');
    }
    return spec;
  }

  int _framesOf(PlayerAnimation animation) =>
      _specOf(animation).frames(_catalog.fps);

  bool _loops(PlayerAnimation animation) => _specOf(animation).loop;
}

class _Asked {
  _Asked(this.ticket, this.animation, this.facing);

  final int ticket;
  final PlayerAnimation animation;
  final AnimalFacing facing;
}
