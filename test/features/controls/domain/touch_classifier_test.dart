import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/controls/domain/entities/controls_rules.dart';
import 'package:querencia/features/controls/domain/entities/touch_event.dart';
import 'package:querencia/features/controls/domain/services/touch_classifier.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';

void main() {
  const rules = ControlsRules(
    joystickBaseDp: 112,
    joystickThumbDp: 48,
    joystickRestOpacity: 0.4,
    restZoneDp: 128,
    holdMilliseconds: 200,
    tapSlopDp: 8,
    runTiltThreshold: 0.5,
    walkTilesPerSecond: 1.6,
    runTilesPerSecond: 3.5,
    walkTiredTilesPerSecond: 0.96,
    pathCellTiles: 0.5,
    stuckSeconds: 0.5,
    dogMinTiles: 2,
    dogMaxTiles: 3,
    dogTilesPerSecond: 4,
    dogRepathSeconds: 0.5,
  );

  late TouchClassifier classifier;

  setUp(() => classifier = TouchClassifier(rules));

  ScreenPoint at(double x, double y) => ScreenPoint(x: x, y: y);
  Duration ms(int milliseconds) => Duration(milliseconds: milliseconds);

  /// A finger down at (100, 300), in the zone of the joystick.
  void touch({int id = 1, bool inZone = true, double x = 100, double y = 300}) {
    expect(
      classifier.down(id: id, position: at(x, y), inZone: inZone),
      isNull,
    );
  }

  group('a short tap', () {
    test('at 199 ms and 8 dp is a tap to go, not a joystick', () {
      touch();

      expect(classifier.tick(ms(199)), isNull);
      expect(classifier.move(id: 1, position: at(108, 300)), isNull);

      expect(classifier.up(1), TouchEvent.shortTap(position: at(100, 300)));
    });

    test('is at the point where the finger went down', () {
      touch(x: 250, y: 310);
      classifier.move(id: 1, position: at(254, 306));

      expect(classifier.up(1), TouchEvent.shortTap(position: at(250, 310)));
    });

    test(
      'at 8 dp in a straight line is still short; a diagonal of more is not',
      () {
        touch();
        expect(classifier.move(id: 1, position: at(105, 305)), isNull);
        expect(classifier.up(1), isA<ShortTap>());

        touch(id: 2);
        // 6 dp across and 6 down is 8.49 dp in a straight line.
        expect(
          classifier.move(id: 2, position: at(106, 306)),
          isA<JoystickShown>(),
        );
      },
    );

    test(
      'is not made by a finger that only stayed still and let go at once',
      () {
        touch();

        expect(classifier.up(1), TouchEvent.shortTap(position: at(100, 300)));
      },
    );

    test('with a tremble of 8 dp or less does not become a drag', () {
      touch();

      for (final x in [102.0, 98.0, 107.0, 93.0, 100.0, 108.0]) {
        expect(
          classifier.move(id: 1, position: at(x, 300)),
          isNull,
          reason: '$x',
        );
      }
      expect(classifier.up(1), isA<ShortTap>());
    });

    test(
      'is measured from where the finger went down, not from its last move',
      () {
        touch();
        expect(classifier.move(id: 1, position: at(107, 300)), isNull);
        // 7 dp further from the last move, 14 dp from the start.
        expect(
          classifier.move(id: 1, position: at(114, 300)),
          isA<JoystickShown>(),
        );
      },
    );

    test('two in a row are two taps', () {
      touch();
      expect(classifier.up(1), isA<ShortTap>());

      touch(id: 2, x: 140, y: 280);
      expect(classifier.up(2), TouchEvent.shortTap(position: at(140, 280)));
    });

    test('is also the one of a finger that goes on after the first 199 ms', () {
      touch();
      classifier
        ..tick(ms(120))
        ..tick(ms(79));

      expect(classifier.up(1), isA<ShortTap>());
    });
  });

  group('a hold', () {
    test('at exactly 200 ms shows the joystick where the finger went down', () {
      touch();

      expect(classifier.tick(ms(200)), isA<JoystickShown>());
    });

    test(
      'shows it with the origin at the point of the touch and no offset',
      () {
        touch(x: 90, y: 310);

        expect(
          classifier.tick(ms(200)),
          TouchEvent.joystickShown(origin: at(90, 310), offset: at(0, 0)),
        );
      },
    );

    test('does not show it before 200 ms, with steps that add up', () {
      touch();

      expect(classifier.tick(ms(100)), isNull);
      expect(classifier.tick(ms(99)), isNull);
      expect(classifier.tick(ms(1)), isA<JoystickShown>());
    });

    test('shows it once, not at every step', () {
      touch();
      expect(classifier.tick(ms(200)), isA<JoystickShown>());

      expect(classifier.tick(ms(16)), isNull);
      expect(classifier.tick(ms(500)), isNull);
    });

    test(
      'with the finger still a bit away has the origin where it went down',
      () {
        touch();
        classifier.move(id: 1, position: at(105, 303));

        expect(
          classifier.tick(ms(250)),
          TouchEvent.joystickShown(origin: at(100, 300), offset: at(5, 3)),
        );
      },
    );

    test('a step that goes over the time shows it all the same', () {
      touch();

      expect(classifier.tick(ms(5000)), isA<JoystickShown>());
    });

    test(
      'is not a tap when the finger is lifted: it releases the joystick',
      () {
        touch();
        classifier.tick(ms(200));

        expect(classifier.up(1), const TouchEvent.joystickReleased());
      },
    );

    test('can be a tap to go in the next touch', () {
      touch();
      classifier
        ..tick(ms(200))
        ..up(1);

      touch(id: 2);

      expect(classifier.up(2), isA<ShortTap>());
    });
  });

  group('a drag', () {
    test('of 9 dp before 200 ms shows the joystick at once', () {
      touch();

      expect(
        classifier.move(id: 1, position: at(109, 300)),
        TouchEvent.joystickShown(origin: at(100, 300), offset: at(9, 0)),
      );
    });

    test('is centred where the finger went down and not where it is', () {
      touch(x: 60, y: 320);

      final event = classifier.move(id: 1, position: at(60, 340));

      expect(
        event,
        TouchEvent.joystickShown(origin: at(60, 320), offset: at(0, 20)),
      );
    });

    test('goes on moving the joystick with the offset from the origin', () {
      touch();
      classifier.move(id: 1, position: at(120, 300));

      expect(
        classifier.move(id: 1, position: at(130, 280)),
        TouchEvent.joystickMoved(offset: at(30, -20)),
      );
      expect(
        classifier.move(id: 1, position: at(100, 300)),
        TouchEvent.joystickMoved(offset: at(0, 0)),
      );
    });

    test('does not go back to a tap when the finger returns to the start', () {
      touch();
      classifier
        ..move(id: 1, position: at(120, 300))
        ..move(id: 1, position: at(100, 300));

      expect(classifier.up(1), const TouchEvent.joystickReleased());
    });

    test('does not lose the joystick when it leaves the zone', () {
      touch();
      classifier.move(id: 1, position: at(120, 300));

      // Far away, out of the lower half of the screen.
      expect(
        classifier.move(id: 1, position: at(700, 20)),
        TouchEvent.joystickMoved(offset: at(600, -280)),
      );
    });

    test('keeps the finger as the joystick after the time to hold as well', () {
      touch();
      classifier.tick(ms(300));

      expect(
        classifier.move(id: 1, position: at(140, 300)),
        TouchEvent.joystickMoved(offset: at(40, 0)),
      );
    });
  });

  group('a finger outside the zone of the joystick', () {
    test('that taps is a tap to go', () {
      touch(inZone: false, x: 600, y: 100);

      expect(classifier.up(1), TouchEvent.shortTap(position: at(600, 100)));
    });

    test('that stays 200 ms or more does nothing, never the joystick', () {
      touch(inZone: false);

      expect(classifier.tick(ms(200)), isNull);
      expect(classifier.tick(ms(1000)), isNull);
      expect(classifier.up(1), const TouchEvent.ignored());
    });

    test('that has been down for 199 ms still taps', () {
      touch(inZone: false);
      classifier.tick(ms(199));

      expect(classifier.up(1), isA<ShortTap>());
    });

    test('that drags more than 8 dp is ignored, and all of its moves', () {
      touch(inZone: false);

      expect(
        classifier.move(id: 1, position: at(120, 300)),
        const TouchEvent.ignored(),
      );
      expect(
        classifier.move(id: 1, position: at(300, 200)),
        const TouchEvent.ignored(),
      );
      expect(classifier.up(1), const TouchEvent.ignored());
    });

    test('that drags and comes back is not a tap', () {
      touch(inZone: false);
      classifier
        ..move(id: 1, position: at(130, 300))
        ..move(id: 1, position: at(100, 300));

      expect(classifier.up(1), const TouchEvent.ignored());
    });

    test('does not stop the next touch from being a joystick', () {
      touch(inZone: false);
      classifier.up(1);

      touch(id: 2);

      expect(classifier.tick(ms(200)), isA<JoystickShown>());
    });
  });

  group('a second finger', () {
    test('is ignored while the first is deciding', () {
      touch();

      expect(
        classifier.down(id: 2, position: at(400, 100), inZone: false),
        const TouchEvent.ignored(),
      );
      expect(
        classifier.move(id: 2, position: at(450, 100)),
        const TouchEvent.ignored(),
      );
      expect(classifier.up(2), const TouchEvent.ignored());
      // The first one has not changed.
      expect(classifier.up(1), TouchEvent.shortTap(position: at(100, 300)));
    });

    test('is ignored while the first is the joystick', () {
      touch();
      classifier.tick(ms(200));

      expect(
        classifier.down(id: 2, position: at(400, 100), inZone: false),
        const TouchEvent.ignored(),
      );
      expect(classifier.up(2), const TouchEvent.ignored());
      // The joystick goes on with the first finger.
      expect(
        classifier.move(id: 1, position: at(130, 300)),
        TouchEvent.joystickMoved(offset: at(30, 0)),
      );
    });

    test('in the zone of the joystick is ignored too', () {
      touch();

      expect(
        classifier.down(id: 2, position: at(60, 340), inZone: true),
        const TouchEvent.ignored(),
      );
    });

    test('that goes down and up while the first is still is not a tap', () {
      touch();
      classifier.down(id: 2, position: at(400, 100), inZone: false);

      expect(classifier.up(2), const TouchEvent.ignored());
    });

    test('lifted after the first one is ignored as well', () {
      touch();
      classifier
        ..down(id: 2, position: at(400, 100), inZone: false)
        ..up(1);

      expect(classifier.up(2), const TouchEvent.ignored());
      // And the next touch is accepted.
      touch(id: 3);
      expect(classifier.up(3), isA<ShortTap>());
    });
  });

  group('without a finger', () {
    test('a step of time does nothing', () {
      expect(classifier.tick(ms(1000)), isNull);
    });

    test('a move of a finger that never went down is ignored', () {
      expect(
        classifier.move(id: 7, position: at(10, 10)),
        const TouchEvent.ignored(),
      );
    });

    test('lifting a finger that never went down is ignored', () {
      expect(classifier.up(7), const TouchEvent.ignored());
    });

    test('a negative step of time does not count', () {
      touch();

      expect(classifier.tick(const Duration(milliseconds: -500)), isNull);
      expect(classifier.tick(ms(199)), isNull);
    });
  });

  group('cancelling', () {
    test(
      'while the joystick is shown releases it and frees the classifier',
      () {
        touch();
        classifier.tick(ms(200));

        expect(classifier.cancel(), const TouchEvent.joystickReleased());

        touch(id: 2);
        expect(classifier.up(2), isA<ShortTap>());
      },
    );

    test('while the finger is deciding says nothing and starts again', () {
      touch();
      classifier.tick(ms(150));

      expect(classifier.cancel(), isNull);

      // The time of the old finger does not count for the next.
      touch(id: 2);
      expect(classifier.tick(ms(100)), isNull);
      expect(classifier.up(2), isA<ShortTap>());
    });

    test('without a finger says nothing', () {
      expect(classifier.cancel(), isNull);
    });

    test('makes the lift of the cancelled finger an ignored one', () {
      touch();
      classifier.cancel();

      expect(classifier.up(1), const TouchEvent.ignored());
    });

    test('of an ignored finger frees the classifier', () {
      touch(inZone: false);
      classifier.move(id: 1, position: at(300, 300));

      expect(classifier.cancel(), isNull);

      touch(id: 2);
      expect(classifier.up(2), isA<ShortTap>());
    });
  });

  group('the rules', () {
    test('give the time to hold', () {
      classifier = TouchClassifier(rules.copyWith(holdMilliseconds: 500));
      touch();

      expect(classifier.tick(ms(499)), isNull);
      expect(classifier.tick(ms(1)), isA<JoystickShown>());
    });

    test('give the distance of a tap', () {
      classifier = TouchClassifier(rules.copyWith(tapSlopDp: 20));
      touch();

      expect(classifier.move(id: 1, position: at(115, 300)), isNull);
      expect(classifier.up(1), isA<ShortTap>());

      touch(id: 2);
      expect(
        classifier.move(id: 2, position: at(121, 300)),
        isA<JoystickShown>(),
      );
    });
  });

  group('the hole of the action button is interface', () {
    TouchEvent? holeDown(int id, {double x = 720, double y = 304}) =>
        classifier.down(
          id: id,
          position: at(x, y),
          inZone: false,
          inHole: true,
        );

    test('a short tap in the hole is no tap to go and no joystick', () {
      expect(
        holeDown(1),
        TouchEvent.interfaceDown(id: 1, position: at(720, 304)),
      );
      expect(classifier.tick(ms(100)), isNull);
      expect(
        classifier.up(1),
        TouchEvent.interfaceUp(id: 1, position: at(720, 304)),
      );
      expect(classifier.hasFinger, isFalse);
    });

    test('held and dragged in the hole: never a route or the joystick', () {
      holeDown(1);
      expect(classifier.tick(ms(500)), isNull);
      expect(
        classifier.move(id: 1, position: at(700, 290)),
        TouchEvent.interfaceMoved(id: 1, position: at(700, 290)),
      );
      expect(classifier.joystickShown, isFalse);
      expect(
        classifier.up(1),
        TouchEvent.interfaceUp(id: 1, position: at(700, 290)),
      );
    });

    test('a finger of the interface does not count as the ground finger', () {
      holeDown(1);
      expect(classifier.hasFinger, isFalse);
      touch(id: 2);
      expect(classifier.up(2), isA<ShortTap>());
    });

    test('with the joystick active, a second finger in the hole presses', () {
      touch();
      expect(classifier.tick(ms(200)), isA<JoystickShown>());
      expect(holeDown(2), isA<InterfaceDown>());
      expect(
        classifier.move(id: 1, position: at(130, 300)),
        isA<JoystickMoved>(),
      );
      expect(classifier.up(2), isA<InterfaceUp>());
      expect(classifier.joystickShown, isTrue);
      expect(classifier.up(1), isA<JoystickReleased>());
    });

    test('with a ground finger still deciding, the hole works too', () {
      touch();
      expect(holeDown(2), isA<InterfaceDown>());
      expect(classifier.up(1), isA<ShortTap>());
    });

    test('an interface finger that slides out stays interface', () {
      holeDown(1);
      expect(
        classifier.move(id: 1, position: at(400, 100)),
        TouchEvent.interfaceMoved(id: 1, position: at(400, 100)),
      );
      expect(classifier.joystickShown, isFalse);
      expect(
        classifier.up(1),
        TouchEvent.interfaceUp(id: 1, position: at(400, 100)),
      );
    });

    test('a ground finger that slides into the hole stays ground', () {
      touch(inZone: false, x: 400, y: 100);
      expect(
        classifier.move(id: 1, position: at(402, 102)),
        isNull,
      );
      expect(classifier.up(1), isA<ShortTap>());

      touch();
      expect(
        classifier.move(id: 1, position: at(300, 300)),
        isA<JoystickShown>(),
      );
      expect(
        classifier.move(id: 1, position: at(720, 304)),
        isA<JoystickMoved>(),
      );
    });

    test('two fingers in the hole are both followed (the model picks)', () {
      expect(holeDown(1), isA<InterfaceDown>());
      expect(holeDown(2, x: 700), isA<InterfaceDown>());
      expect(classifier.up(2), isA<InterfaceUp>());
      expect(classifier.up(1), isA<InterfaceUp>());
    });

    test('the same finger going down twice is ignored the second time', () {
      holeDown(1);
      expect(holeDown(1), isA<TouchIgnored>());
    });

    test('a ground finger cannot also go down in the hole', () {
      touch();
      expect(holeDown(1), isA<TouchIgnored>());
    });

    test('cancel forgets the interface fingers', () {
      holeDown(1);
      expect(classifier.cancel(), isNull);
      expect(classifier.up(1), isA<TouchIgnored>());
    });

    test('cancel keeps releasing the joystick', () {
      touch();
      classifier.tick(ms(200));
      holeDown(2);
      expect(classifier.cancel(), isA<JoystickReleased>());
      expect(classifier.up(2), isA<TouchIgnored>());
    });

    test('the events compare by value', () {
      expect(
        TouchEvent.interfaceDown(id: 1, position: at(1, 2)),
        TouchEvent.interfaceDown(id: 1, position: at(1, 2)),
      );
      expect(
        TouchEvent.interfaceUp(id: 1, position: at(1, 2)),
        isNot(TouchEvent.interfaceUp(id: 2, position: at(1, 2))),
      );
    });
  });

  group('TouchEvent', () {
    test('compare by value', () {
      expect(
        TouchEvent.shortTap(position: at(1, 2)),
        TouchEvent.shortTap(position: at(1, 2)),
      );
      expect(
        TouchEvent.shortTap(position: at(1, 2)),
        isNot(TouchEvent.shortTap(position: at(2, 1))),
      );
      expect(const TouchEvent.ignored(), const TouchEvent.ignored());
      expect(
        const TouchEvent.joystickReleased(),
        isNot(const TouchEvent.ignored()),
      );
    });
  });
}
