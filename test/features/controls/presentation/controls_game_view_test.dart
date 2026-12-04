import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/core/l10n/generated/app_localizations.dart';
import 'package:querencia/features/controls/domain/entities/joystick_side.dart';
import 'package:querencia/features/controls/domain/entities/movement_state.dart';
import 'package:querencia/features/controls/presentation/widgets/controls_game_view.dart';
import 'package:querencia/features/controls/presentation/widgets/touch_surface.dart';
import 'package:querencia/game/controls/controls_game.dart';

import '../../../support/controls_game_harness.dart';

/// The view of the game of the controls: the Flame game under a surface that
/// gives it the fingers. The game is the real one, on the big map, and the
/// time goes by with the frames of the test.
void main() {
  late ControlsGameHarness h;

  setUpAll(() async {
    h = await ControlsGameHarness.load();
  });

  Future<ControlsGame> pumpView(
    WidgetTester tester, {
    JoystickSide side = JoystickSide.left,
    ValueNotifier<JoystickSide>? sides,
    void Function(ControlsGame)? onCreated,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 360)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    late ControlsGame game;
    var created = 0;
    Widget view(JoystickSide current) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ControlsGameView(
        setup: h.setup,
        side: current,
        createGame: (setup, side) {
          created++;
          game = ControlsGame(
            setup: setup,
            bundle: h.fixture.bundle,
            joystickSide: side,
          );
          onCreated?.call(game);
          return game;
        },
      ),
    );

    await tester.runAsync(() async {
      await tester.pumpWidget(view(side));
      await game.toBeLoaded();
    });
    await tester.pump();
    expect(created, 1);
    return game;
  }

  /// Lets frames go by in steps of 50 ms, as the ticker of the game would.
  Future<void> frames(WidgetTester tester, int milliseconds) async {
    for (var left = milliseconds; left > 0; left -= 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  group('ControlsGameView', () {
    testWidgets('shows the game under a surface that gives it the fingers', (
      tester,
    ) async {
      await pumpView(tester);

      expect(find.byType(GameWidget<ControlsGame>), findsOneWidget);
      expect(find.byType(TouchSurface), findsOneWidget);
    });

    testWidgets('gives the game the finger that goes down and stays', (
      tester,
    ) async {
      final game = await pumpView(tester);

      await tester.startGesture(const Offset(200, 250));
      await frames(tester, 250);

      expect(game.joystick.isShown, isTrue);
      expect(game.joystick.position.x, 200);
    });

    testWidgets('gives the game the moves of the finger', (tester) async {
      final game = await pumpView(tester);
      final before = h.playerOnScreen(game);

      final finger = await tester.startGesture(const Offset(200, 250));
      await frames(tester, 250);
      await finger.moveTo(const Offset(222, 250));
      await frames(tester, 500);

      expect(game.movementState, MovementState.running);
      expect(h.playerOnScreen(game).x, greaterThan(before.x + 50));
    });

    testWidgets('gives the game the finger that is lifted', (tester) async {
      final game = await pumpView(tester);
      final finger = await tester.startGesture(const Offset(200, 250));
      await frames(tester, 250);
      expect(game.joystick.isShown, isTrue);

      await finger.up();
      await tester.pump();

      expect(game.joystick.isShown, isFalse);
    });

    testWidgets('gives the game a short tap, which is a route', (tester) async {
      final game = await pumpView(tester);

      final finger = await tester.startGesture(const Offset(500, 100));
      await frames(tester, 100);
      await finger.up();
      await frames(tester, 100);

      expect(game.hasRoute, isTrue);
      expect(game.marker.isShown, isTrue);
    });

    testWidgets('tells the game when the touch is cancelled', (tester) async {
      final game = await pumpView(tester);
      final finger = await tester.startGesture(const Offset(200, 250));
      await frames(tester, 250);
      await finger.moveTo(const Offset(222, 250));
      await frames(tester, 100);

      await finger.cancel();
      await tester.pump();

      expect(game.joystick.isShown, isFalse);
      expect(game.movementState, MovementState.idle);
    });

    testWidgets('gives each finger its own number, so a second one is '
        'ignored', (tester) async {
      final game = await pumpView(tester);

      await tester.startGesture(const Offset(200, 250), pointer: 1);
      await frames(tester, 250);
      final second = await tester.startGesture(
        const Offset(600, 100),
        pointer: 2,
      );
      await frames(tester, 50);
      await second.up();
      await frames(tester, 100);

      expect(game.joystick.isShown, isTrue);
      expect(game.hasRoute, isFalse);
    });

    testWidgets('gives the positions on the canvas, not on the screen', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late ControlsGame game;
      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Padding(
              padding: const EdgeInsets.only(left: 100),
              child: ControlsGameView(
                setup: h.setup,
                side: JoystickSide.left,
                createGame: (setup, side) => game = ControlsGame(
                  setup: setup,
                  bundle: h.fixture.bundle,
                  joystickSide: side,
                ),
              ),
            ),
          ),
        );
        await game.toBeLoaded();
      });
      await tester.pump();

      // The finger is at 300 of the screen: 200 of the canvas.
      await tester.startGesture(const Offset(300, 250));
      await frames(tester, 250);

      expect(game.joystick.isShown, isTrue);
      expect(game.joystick.position.x, 200);
    });

    testWidgets('puts the joystick on the side that it is given', (
      tester,
    ) async {
      final game = await pumpView(tester, side: JoystickSide.right);

      expect(game.joystickSide, JoystickSide.right);
      expect(game.joystick.position.x, 704);
    });

    testWidgets('makes the game once and follows the side that changes', (
      tester,
    ) async {
      var created = 0;
      late ControlsGame game;
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Widget view(JoystickSide side) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ControlsGameView(
          setup: h.setup,
          side: side,
          createGame: (setup, current) {
            created++;
            return game = ControlsGame(
              setup: setup,
              bundle: h.fixture.bundle,
              joystickSide: current,
            );
          },
        ),
      );
      await tester.runAsync(() async {
        await tester.pumpWidget(view(JoystickSide.left));
        await game.toBeLoaded();
      });
      await tester.pump();
      expect(game.joystick.position.x, 96);

      await tester.pumpWidget(view(JoystickSide.right));
      await tester.pumpWidget(view(JoystickSide.right));

      expect(created, 1);
      expect(game.joystickSide, JoystickSide.right);
      expect(game.joystick.position.x, 704);
    });

    testWidgets('gives the button its texts in the language, and changes them '
        'when the language changes', (tester) async {
      late ControlsGame game;
      tester.view
        ..physicalSize = const Size(800, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Widget view(Locale locale) => MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ControlsGameView(
          setup: h.setup,
          side: JoystickSide.left,
          createGame: (setup, side) => game = ControlsGame(
            setup: setup,
            bundle: h.fixture.bundle,
            joystickSide: side,
          ),
        ),
      );
      await tester.runAsync(() async {
        await tester.pumpWidget(view(const Locale('es')));
        await game.toBeLoaded();
      });
      await tester.pump();
      expect(game.action.button.text, 'Usar');

      await tester.pumpWidget(view(const Locale('en')));
      await tester.pump();

      expect(game.action.button.text, 'Use');
      expect(game.action.button.actionId, 'use');
    });
  });
}
