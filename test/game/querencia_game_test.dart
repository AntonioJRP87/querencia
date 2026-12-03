import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/ui/app_colors.dart';
import 'package:querencia/game/components/pulse_component.dart';
import 'package:querencia/game/querencia_game.dart';

void main() {
  Future<QuerenciaGame> pumpGame(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final game = QuerenciaGame();
    await tester.pumpWidget(GameWidget(game: game));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    return game;
  }

  testWidgets('has a single component in its world: the pulse', (
    tester,
  ) async {
    final game = await pumpGame(tester);

    expect(game.world.children, hasLength(1));
    expect(game.world.children.single, isA<PulseComponent>());
  });

  testWidgets('has the paper colour of the interface as background', (
    tester,
  ) async {
    final game = await pumpGame(tester);

    expect(game.backgroundColor(), AppColors.paper);
  });

  testWidgets('looks at the middle of the world, where the pulse is', (
    tester,
  ) async {
    final game = await pumpGame(tester);

    expect(game.camera.viewfinder.anchor, Anchor.center);
    final pulse = game.world.children.single as PulseComponent;
    expect(pulse.position.x, 0);
    expect(pulse.position.y, 0);
  });

  testWidgets('animates with the frames of the game', (tester) async {
    final game = await pumpGame(tester);
    final pulse = game.world.children.single as PulseComponent;
    final before = pulse.angle;

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(pulse.angle, isNot(before));
  });

  testWidgets('does not break when the window changes size', (tester) async {
    await pumpGame(tester);

    tester.view.physicalSize = const Size(1200, 540);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
  });
}
