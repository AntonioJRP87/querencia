import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/animal_art/domain/entities/animal_facing.dart';
import 'package:querencia/features/player/domain/entities/player_animation.dart';
import 'package:querencia/features/player/domain/entities/player_failures.dart';
import 'package:querencia/features/player/domain/entities/player_layer.dart';
import 'package:querencia/features/player/domain/entities/player_look.dart';
import 'package:querencia/features/player/domain/player_channel.dart';
import 'package:querencia/features/player/domain/services/player_animation_state.dart';
import 'package:querencia/features/player/domain/usecases/change_player_look.dart';
import 'package:querencia/features/player/domain/usecases/play_player_animation.dart';
import 'package:querencia/features/player/domain/usecases/set_player_tired.dart';

import '../../../../support/mock_player_repository.dart';

class _MockPlayerHandle extends Mock implements PlayerHandle {}

void main() {
  late PlayerChannel channel;
  late _MockPlayerHandle handle;
  late PlayerAnimationTicketController controller;

  setUpAll(() => registerFallbackValue(PlayerAnimation.idle));

  setUp(() {
    channel = PlayerChannel();
    handle = _MockPlayerHandle();
    controller = PlayerAnimationTicketController();
    when(() => handle.catalog).thenReturn(testPlayerCatalog);
    when(
      () => handle.play(
        any(),
        facing: any(named: 'facing'),
        tool: any(named: 'tool'),
      ),
    ).thenReturn(controller.ticket);
  });

  group('PlayerChannel', () {
    test('has no player until one is attached', () {
      expect(channel.current, isNull);

      channel.attach(handle);

      expect(channel.current, same(handle));
    });

    test('detach lets the player go', () {
      channel
        ..attach(handle)
        ..detach(handle);

      expect(channel.current, isNull);
    });

    test('there is one player: the last attached', () {
      final other = _MockPlayerHandle();

      channel
        ..attach(handle)
        ..attach(other);

      expect(channel.current, same(other));
    });

    test('a player that is not the current one cannot detach the current '
        'one', () {
      final other = _MockPlayerHandle();
      channel
        ..attach(handle)
        ..attach(other)
        ..detach(handle);

      expect(channel.current, same(other));
    });
  });

  group('PlayerAnimationTicketController', () {
    test('started and then finished', () async {
      controller
        ..markStarted()
        ..markFinished(FinishReason.completed);

      expect(await controller.ticket.started, isTrue);
      expect(await controller.ticket.finished, FinishReason.completed);
    });

    test('finished without starting says it never started', () async {
      controller.markFinished(FinishReason.failed);

      expect(await controller.ticket.started, isFalse);
      expect(await controller.ticket.finished, FinishReason.failed);
    });

    test('marking twice changes nothing', () async {
      controller
        ..markStarted()
        ..markStarted()
        ..markFinished(FinishReason.interrupted)
        ..markFinished(FinishReason.completed);

      expect(await controller.ticket.finished, FinishReason.interrupted);
    });
  });

  group('PlayPlayerAnimation', () {
    Future<Either<Failure, PlayerAnimationTicket>> play(
      PlayerAnimation animation, {
      AnimalFacing? facing,
      String? tool,
    }) => PlayPlayerAnimation(channel: channel)(
      PlayerAnimationRequest(animation: animation, facing: facing, tool: tool),
    );

    test('without a player, it is a NoPlayerFailure', () async {
      final result = await play(PlayerAnimation.pet);

      expect(result.getLeft().toNullable(), const NoPlayerFailure());
    });

    test('asks the player for the animation and gives its ticket', () async {
      channel.attach(handle);

      final result = await play(PlayerAnimation.pet, facing: AnimalFacing.ne);

      expect(result.getRight().toNullable(), same(controller.ticket));
      verify(
        () => handle.play(PlayerAnimation.pet, facing: AnimalFacing.ne),
      ).called(1);
    });

    test('without a tool, the player gets the tool by default', () async {
      channel.attach(handle);

      await play(PlayerAnimation.dig);

      verify(() => handle.play(PlayerAnimation.dig, tool: 'hoe')).called(1);
    });

    test('with a tool asked for, the player gets it', () async {
      channel.attach(handle);

      await play(PlayerAnimation.dig, tool: 'spade');

      verify(() => handle.play(PlayerAnimation.dig, tool: 'spade')).called(1);
    });

    test('a tool that the animation does not use is a failure and the '
        'player is not asked', () async {
      channel.attach(handle);

      final result = await play(PlayerAnimation.pet, tool: 'hoe');

      expect(
        result.getLeft().toNullable(),
        const InvalidToolFailure(PlayerAnimation.pet, 'hoe'),
      );
      verifyNever(
        () => handle.play(
          any(),
          facing: any(named: 'facing'),
          tool: any(named: 'tool'),
        ),
      );
    });

    test('an animation that the catalog does not have is a failure', () async {
      channel.attach(handle);

      final result = await play(PlayerAnimation.sleep);

      expect(result.getLeft().toNullable(), isA<UnexpectedFailure>());
    });

    test('the ticket tells when the animation starts and when it '
        'ends', () async {
      channel.attach(handle);
      final ticket = (await play(PlayerAnimation.pet)).getRight().toNullable()!;
      var started = false;
      FinishReason? finished;
      ticket.started.then((value) => started = value).ignore();
      ticket.finished.then((value) => finished = value).ignore();

      await pumpEventQueue();
      expect(started, isFalse);
      expect(finished, isNull);

      controller.markStarted();
      await pumpEventQueue();
      expect(started, isTrue);
      expect(finished, isNull);

      controller.markFinished(FinishReason.completed);
      await pumpEventQueue();
      expect(finished, FinishReason.completed);
    });

    test('an error that the player throws becomes a failure', () async {
      channel.attach(handle);
      when(
        () => handle.play(
          any(),
          facing: any(named: 'facing'),
          tool: any(named: 'tool'),
        ),
      ).thenThrow(StateError('boom'));

      final result = await play(PlayerAnimation.pet);

      expect(result.getLeft().toNullable(), isA<UnexpectedFailure>());
    });
  });

  group('ChangePlayerLook', () {
    const look = PlayerLook(
      silhouette: 's2',
      skinTone: 'tone-3',
      hairstyle: 'short',
      hairColor: 'brown',
      outfit: 'workwear',
    );

    setUpAll(() => registerFallbackValue(look));

    test('without a player, it is a NoPlayerFailure', () async {
      final result = await ChangePlayerLook(channel: channel)(look);

      expect(result.getLeft().toNullable(), const NoPlayerFailure());
    });

    test('asks the player for the new look', () async {
      channel.attach(handle);
      when(
        () => handle.changeLook(look),
      ).thenAnswer((_) async => right<Failure, Unit>(unit));

      final result = await ChangePlayerLook(channel: channel)(look);

      expect(result, right<Failure, Unit>(unit));
      verify(() => handle.changeLook(look)).called(1);
    });

    test('gives back the failure with the layer that failed', () async {
      channel.attach(handle);
      const failure = PlayerArtFailure(
        PlayerLayer.body('s2'),
        'assets/player/player-body-s2.json cannot be read',
      );
      when(
        () => handle.changeLook(look),
      ).thenAnswer((_) async => left(failure));

      final result = await ChangePlayerLook(channel: channel)(look);

      expect(result.getLeft().toNullable(), failure);
    });

    test('an error that the player throws becomes a failure', () async {
      channel.attach(handle);
      when(() => handle.changeLook(any())).thenThrow(StateError('boom'));

      final result = await ChangePlayerLook(channel: channel)(look);

      expect(result.getLeft().toNullable(), isA<UnexpectedFailure>());
    });
  });

  group('SetPlayerTired', () {
    test('without a player, it is a NoPlayerFailure', () async {
      final result = await SetPlayerTired(channel: channel)(true);

      expect(result.getLeft().toNullable(), const NoPlayerFailure());
    });

    test('switches the player to without energy and back', () async {
      channel.attach(handle);

      expect(
        await SetPlayerTired(channel: channel)(true),
        right<Failure, Unit>(unit),
      );
      expect(
        await SetPlayerTired(channel: channel)(false),
        right<Failure, Unit>(unit),
      );

      verifyInOrder([
        () => handle.setTired(tired: true),
        () => handle.setTired(tired: false),
      ]);
    });

    test('an error that the player throws becomes a failure', () async {
      channel.attach(handle);
      when(
        () => handle.setTired(tired: any(named: 'tired')),
      ).thenThrow(StateError('boom'));

      final result = await SetPlayerTired(channel: channel)(true);

      expect(result.getLeft().toNullable(), isA<UnexpectedFailure>());
    });
  });
}
