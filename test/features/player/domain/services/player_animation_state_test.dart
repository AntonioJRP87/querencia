import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_catalog.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';
import 'package:querencia/features/player/domain/services/player_animation_state.dart';

/// A catalog with the durations of the plan (12 fps).
PlayerCatalog _catalog() {
  const seconds = {
    PlayerAnimation.idle: 1.0,
    PlayerAnimation.walk: 1.0,
    PlayerAnimation.run: 0.67,
    PlayerAnimation.walkTired: 1.33,
    PlayerAnimation.sleep: 2.0,
    PlayerAnimation.dig: 1.0,
    PlayerAnimation.water: 1.17,
  };
  const loops = {
    PlayerAnimation.idle,
    PlayerAnimation.walk,
    PlayerAnimation.run,
    PlayerAnimation.walkTired,
    PlayerAnimation.sleep,
  };
  return PlayerCatalog(
    fps: 12,
    silhouettes: const ['s1'],
    skinTones: const [],
    hairstyles: const [],
    hairColors: const [],
    outfits: const [],
    tools: const [],
    animations: [
      for (final a in PlayerAnimation.values)
        PlayerAnimationSpec(
          animation: a,
          seconds: seconds[a] ?? 1.0,
          loop: loops.contains(a),
          tools: const [],
        ),
    ],
    defaultLook: const PlayerLook(
      silhouette: 's1',
      skinTone: 't',
      hairstyle: 'h',
      hairColor: 'c',
      outfit: 'o',
    ),
  );
}

/// A step a bit longer than 1/12 s (which is not a whole number of
/// microseconds), so that many steps add up to at least as many frames.
const _frame = Duration(microseconds: 83334);

const _still = PlayerMovement(
  animation: PlayerAnimation.idle,
  playback: 1,
  facing: AnimalFacing.ne,
);

PlayerMovement _walking([AnimalFacing facing = AnimalFacing.e]) =>
    PlayerMovement(
      animation: PlayerAnimation.walk,
      playback: 1,
      facing: facing,
    );

void main() {
  late PlayerAnimationState state;

  setUp(() => state = PlayerAnimationState(_catalog()));

  void step(
    int frames, {
    PlayerMovement movement = _still,
    bool tired = false,
  }) {
    for (var i = 0; i < frames; i++) {
      state.advance(_frame, movement: movement, tired: tired);
    }
  }

  group('moving (RF-19)', () {
    test('plays the animation of the movement in its direction', () {
      step(3, movement: _walking());

      expect(state.animation, PlayerAnimation.walk);
      expect(state.facing, AnimalFacing.e);
      expect(state.frame, 3);
    });

    test('a loop goes back to its first frame', () {
      step(13, movement: _walking());

      expect(state.frame, 1);
    });

    test('plays faster with the playback of the movement', () {
      step(
        2,
        movement: const PlayerMovement(
          animation: PlayerAnimation.run,
          playback: 1.5,
          facing: AnimalFacing.s,
        ),
      );

      expect(state.animation, PlayerAnimation.run);
      expect(state.frame, 3);
    });

    test('a change of animation starts it at its first frame', () {
      step(5, movement: _walking());
      step(
        1,
        movement: const PlayerMovement(
          animation: PlayerAnimation.run,
          playback: 1,
          facing: AnimalFacing.e,
        ),
      );

      expect(state.animation, PlayerAnimation.run);
      expect(state.frame, 1);
    });

    test('without energy, walking is walking without energy', () {
      step(2, movement: _walking(), tired: true);

      expect(state.animation, PlayerAnimation.walkTired);
      step(15, movement: _walking(), tired: true);
      expect(state.frame, 1);
    });

    test('without energy, resting and running do not change', () {
      step(1, tired: true);
      expect(state.animation, PlayerAnimation.idle);

      step(
        1,
        movement: const PlayerMovement(
          animation: PlayerAnimation.run,
          playback: 1,
          facing: AnimalFacing.e,
        ),
        tired: true,
      );
      expect(state.animation, PlayerAnimation.run);
    });
  });

  group('an animation asked for (RF-18, RF-26)', () {
    test('does not start until it is ready, and the player goes on', () {
      step(2);
      final ticket = state.request(PlayerAnimation.dig);
      step(3);

      expect(state.animation, PlayerAnimation.idle);
      expect(state.frame, 5);
      expect(state.takeEvents(), isEmpty);

      state.markReady(ticket);

      expect(state.animation, PlayerAnimation.dig);
      expect(state.frame, 0);
      expect(state.facing, AnimalFacing.ne);
      expect(state.takeEvents(), [AnimationStarted(ticket)]);
    });

    test('plays once to the end and goes back to rest in the same '
        'direction', () {
      final ticket = state.request(PlayerAnimation.dig, facing: AnimalFacing.w);
      state
        ..markReady(ticket)
        ..takeEvents();

      step(11);
      expect(state.animation, PlayerAnimation.dig);
      expect(state.frame, 11);
      expect(state.takeEvents(), isEmpty);

      step(1);
      expect(state.animation, PlayerAnimation.idle);
      expect(state.facing, AnimalFacing.w);
      expect(state.frame, 0);
      expect(state.takeEvents(), [
        AnimationFinished(ticket, FinishReason.completed),
      ]);

      // Standing still, it keeps facing where it was asked to, though the
      // movement still says the direction it had before.
      step(5);
      expect(state.animation, PlayerAnimation.idle);
      expect(state.facing, AnimalFacing.w);

      // Until it moves again.
      step(1, movement: _walking());
      expect(state.facing, AnimalFacing.e);
      step(1);
      expect(state.facing, AnimalFacing.ne);
    });

    test('moving interrupts it, and the movement goes on', () {
      final ticket = state.request(PlayerAnimation.water);
      state
        ..markReady(ticket)
        ..takeEvents();
      step(4);

      step(1, movement: _walking(AnimalFacing.n));

      expect(state.animation, PlayerAnimation.walk);
      expect(state.facing, AnimalFacing.n);
      expect(state.isAsked, isFalse);
      expect(state.takeEvents(), [
        AnimationFinished(ticket, FinishReason.interrupted),
      ]);
    });

    test('moving also gives up one that was not ready yet', () {
      final ticket = state.request(PlayerAnimation.dig);
      step(1, movement: _walking());
      state.markReady(ticket);

      expect(state.animation, PlayerAnimation.walk);
      expect(state.takeEvents(), [
        AnimationFinished(ticket, FinishReason.interrupted),
      ]);
    });

    test('a new one in the middle of another starts at its first frame', () {
      final dig = state.request(PlayerAnimation.dig);
      state.markReady(dig);
      step(6);
      state.takeEvents();

      final water = state.request(PlayerAnimation.water);
      step(2);
      expect(state.animation, PlayerAnimation.dig);
      expect(state.frame, 8);

      state.markReady(water);
      expect(state.animation, PlayerAnimation.water);
      expect(state.frame, 0);
      expect(state.takeEvents(), [
        AnimationFinished(dig, FinishReason.interrupted),
        AnimationStarted(water),
      ]);
    });

    test('one asked for in place of another that was not ready yet', () {
      final dig = state.request(PlayerAnimation.dig);
      final water = state.request(PlayerAnimation.water);

      expect(state.takeEvents(), [
        AnimationFinished(dig, FinishReason.interrupted),
      ]);
      state.markReady(dig);
      expect(state.animation, PlayerAnimation.idle);
      state.markReady(water);
      expect(state.animation, PlayerAnimation.water);
    });

    test('one that cannot be loaded is given up and nothing changes', () {
      step(3);
      final ticket = state.request(PlayerAnimation.dig);

      state.markFailed(ticket);

      expect(state.animation, PlayerAnimation.idle);
      expect(state.frame, 3);
      expect(state.isAsked, isFalse);
      expect(state.takeEvents(), [
        AnimationFinished(ticket, FinishReason.failed),
      ]);
    });

    test('sleeping goes on in a loop until the player moves', () {
      final ticket = state.request(PlayerAnimation.sleep);
      state
        ..markReady(ticket)
        ..takeEvents();

      step(50);
      expect(state.animation, PlayerAnimation.sleep);
      expect(state.frame, 2);
      expect(state.takeEvents(), isEmpty);

      step(1, movement: _walking());
      expect(state.animation, PlayerAnimation.walk);
      expect(state.takeEvents(), [
        AnimationFinished(ticket, FinishReason.interrupted),
      ]);
    });

    test('a big jump of time ends it only once, on a frame that exists', () {
      final ticket = state.request(PlayerAnimation.dig);
      state
        ..markReady(ticket)
        ..takeEvents()
        ..advance(
          const Duration(minutes: 1) * 1440,
          movement: _still,
          tired: false,
        );

      expect(state.animation, PlayerAnimation.idle);
      expect(state.frame, inInclusiveRange(0, 11));
      expect(state.takeEvents(), [
        AnimationFinished(ticket, FinishReason.completed),
      ]);
      step(1);
      expect(state.takeEvents(), isEmpty);
    });

    test('a big jump of time on a loop stays on a frame that exists', () {
      state.advance(
        const Duration(hours: 24),
        movement: _walking(),
        tired: true,
      );

      expect(state.frame, inInclusiveRange(0, 15));
    });

    test('a finished or unknown ticket is ignored', () {
      final ticket = state.request(PlayerAnimation.dig);
      state
        ..markFailed(ticket)
        ..takeEvents()
        ..markReady(ticket)
        ..markReady(99)
        ..markFailed(99);

      expect(state.animation, PlayerAnimation.idle);
      expect(state.takeEvents(), isEmpty);
    });
  });

  group('the pause', () {
    test('nothing moves while paused, and it goes on where it was', () {
      final ticket = state.request(PlayerAnimation.dig);
      state.markReady(ticket);
      step(4);

      state.pause();
      step(20);
      expect(state.isPaused, isTrue);
      expect(state.frame, 4);

      state.resume();
      step(1);
      expect(state.frame, 5);
      expect(state.animation, PlayerAnimation.dig);
    });
  });

  test('a change of look keeps the frame: the state does not know the '
      'layers', () {
    step(7, movement: _walking());
    final before = (state.animation, state.facing, state.frame);

    state.advance(Duration.zero, movement: _walking(), tired: false);

    expect((state.animation, state.facing, state.frame), before);
  });
}
