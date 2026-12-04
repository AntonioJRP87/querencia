import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/camera/domain/entities/camera_view.dart';
import 'package:querencia/features/camera/domain/services/camera_bounds.dart';
import 'package:querencia/features/camera/domain/services/camera_follow.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';

void main() {
  const rules = CameraRules(
    zoom: 1,
    settleSeconds: 0.3,
    centralZoneFraction: 0.5,
    snapDp: 0.5,
    followerWeight: 0.25,
  );
  const follow = CameraFollow(rules);

  /// The drawing of the big map, which is also the bounds of the camera.
  const bounds = CameraBounds(
    ScreenRect(left: 0, top: 0, right: 6208, bottom: 1184),
  );

  /// What the camera shows on a canvas of 800 × 360.
  CameraView viewAt(double x, double y) => CameraView(
    center: ScreenPoint(x: x, y: y),
    width: 800,
    height: 360,
  );

  ScreenPoint at(double x, double y) => ScreenPoint(x: x, y: y);

  /// Runs [seconds] in steps of [dt], with the player and the dog still.
  CameraView settle(
    CameraView from,
    ScreenPoint player,
    ScreenPoint dog, {
    double seconds = 3,
    double dt = 1 / 60,
    CameraBounds? limits = bounds,
  }) {
    var view = from;
    for (var t = 0.0; t < seconds; t += dt) {
      view = follow.step(
        view: view,
        player: player,
        dog: dog,
        bounds: limits,
        dt: dt,
      );
    }
    return view;
  }

  group('the point that it follows', () {
    test('is 75 % the player and 25 % the dog', () {
      final view = settle(viewAt(2000, 600), at(2000, 600), at(2200, 600));

      expect(view.center.x, closeTo(2050, 1e-6));
      expect(view.center.y, closeTo(600, 1e-6));
    });

    test('goes after the weight of the rules, whatever it is', () {
      const onlyPlayer = CameraFollow(
        CameraRules(
          zoom: 1,
          settleSeconds: 0.3,
          centralZoneFraction: 0.5,
          snapDp: 0.5,
          followerWeight: 0,
        ),
      );
      final player = at(2000, 600);
      final dog = at(2150, 650);

      var view = viewAt(2000, 600);
      for (var i = 0; i < 300; i++) {
        view = onlyPlayer.step(
          view: view,
          player: player,
          dog: dog,
          bounds: bounds,
          dt: 1 / 60,
        );
      }

      expect(view.center, player);
    });

    test('the dog alone moves the camera a quarter of what it moves', () {
      final still = settle(viewAt(2000, 600), at(2000, 600), at(2100, 600));
      final moved = settle(still, at(2000, 600), at(2160, 600));

      // The dog went 60 px further, and the camera 15 px.
      expect(moved.center.x - still.center.x, closeTo(15, 1e-6));
      expect(moved.center.y, closeTo(still.center.y, 1e-6));
    });

    test(
      'a player that is still with a dog that is still does not move it',
      () {
        final view = viewAt(2000, 600);
        final centred = settle(view, at(2000, 600), at(2000, 600));

        expect(centred.center, view.center);
      },
    );
  });

  group('the delay', () {
    test('covers 98 % of the way in the time that the rules say', () {
      // The dog is with the player so that the point is the player.
      const player = ScreenPoint(x: 2190, y: 600);
      var view = viewAt(2000, 600);
      for (var i = 0; i < 20; i++) {
        view = follow.step(
          view: view,
          player: player,
          dog: player,
          bounds: bounds,
          dt: 0.015,
        );
      }

      // 20 steps of 15 ms are 0.3 s: what is left is e^-4 of the 190 px.
      expect(player.x - view.center.x, closeTo(190 * math.exp(-4), 1e-6));
    });

    test('is a camera that lags behind a player that goes on', () {
      var view = viewAt(2000, 600);
      var x = 2000.0;
      for (var i = 0; i < 120; i++) {
        x += 357 / 60;
        view = follow.step(
          view: view,
          player: at(x, 600),
          dog: at(x, 600),
          bounds: bounds,
          dt: 1 / 60,
        );
      }

      // It never goes ahead of the player and stays a few px behind.
      expect(view.center.x, lessThan(x));
      expect(x - view.center.x, inInclusiveRange(10, 60));
    });

    test('has the player centred before a second has passed', () {
      const player = ScreenPoint(x: 2190, y: 600);
      var view = viewAt(2000, 600);
      var seconds = 0.0;
      while (view.center != player && seconds < 1.5) {
        view = follow.step(
          view: view,
          player: player,
          dog: player,
          bounds: bounds,
          dt: 0.016,
        );
        seconds += 0.016;
      }

      expect(view.center, player);
      expect(seconds, lessThanOrEqualTo(1.0));
    });

    test('is set exactly on the point when it is within the snap distance', () {
      final view = follow.step(
        view: viewAt(2000, 600),
        player: at(2000.4, 600),
        dog: at(2000.4, 600),
        bounds: bounds,
        dt: 1 / 60,
      );

      expect(view.center, at(2000.4, 600));
    });

    test('a step of no time changes nothing, if all is already fine', () {
      final view = viewAt(2000, 600);

      final after = follow.step(
        view: view,
        player: at(2100, 600),
        dog: at(2100, 600),
        bounds: bounds,
        dt: 0,
      );

      expect(after, view);
    });

    test('a negative step is a step of no time', () {
      final view = viewAt(2000, 600);

      expect(
        follow.step(
          view: view,
          player: at(2100, 600),
          dog: at(2100, 600),
          bounds: bounds,
          dt: -1,
        ),
        view,
      );
    });
  });

  group('the limits', () {
    // The border and the corners of the walkable zone of the big map: 128 px
    // from the sides of the drawing.
    const reach = [
      (name: 'left', x: 128.0, y: 600.0),
      (name: 'right', x: 6080.0, y: 600.0),
      (name: 'top', x: 3000.0, y: 128.0),
      (name: 'bottom', x: 3000.0, y: 1056.0),
      (name: 'top left', x: 128.0, y: 128.0),
      (name: 'top right', x: 6080.0, y: 128.0),
      (name: 'bottom left', x: 128.0, y: 1056.0),
      (name: 'bottom right', x: 6080.0, y: 1056.0),
    ];

    test('are never crossed by what is seen, on every side and corner', () {
      for (final place in reach) {
        final player = at(place.x, place.y);
        // The dog is a couple of tiles away, on the side of the map.
        final dog = at(place.x + 100, place.y + 40);
        final view = settle(viewAt(3000, 600), player, dog, seconds: 6);

        final seen = view.rect;
        expect(seen.left, greaterThanOrEqualTo(0 - 1e-9), reason: place.name);
        expect(seen.top, greaterThanOrEqualTo(0 - 1e-9), reason: place.name);
        expect(seen.right, lessThanOrEqualTo(6208 + 1e-9), reason: place.name);
        expect(seen.bottom, lessThanOrEqualTo(1184 + 1e-9), reason: place.name);
      }
    });

    test('keep the player in view at every side and corner', () {
      for (final place in reach) {
        final player = at(place.x, place.y);
        final view = settle(viewAt(3000, 600), player, player, seconds: 6);

        expect(view.rect.contains(player), isTrue, reason: place.name);
      }
    });

    test('stop the camera at the side while the player goes on', () {
      var view = viewAt(5500, 600);
      var x = 5500.0;
      for (var i = 0; i < 600; i++) {
        x = math.min(6080, x + 357 / 60);
        view = follow.step(
          view: view,
          player: at(x, 600),
          dog: at(x - 100, 600),
          bounds: bounds,
          dt: 1 / 60,
        );
      }

      expect(view.center.x, 6208 - 400);
      expect(x, 6080);
    });

    test('win over the central zone when they meet', () {
      // The player at the right limit is 272 px from the centre of the view,
      // outside the central zone of 200: the limit decides.
      final view = settle(viewAt(5000, 600), at(6080, 600), at(6080, 600));

      expect(view.center.x, 6208 - 400);
      expect((view.center.x - 6080).abs(), greaterThan(200));
    });

    test('centre the view when the bounds are smaller than it', () {
      const narrow = CameraBounds(
        ScreenRect(left: 1000, top: 0, right: 1500, bottom: 2000),
      );

      final view = settle(
        viewAt(1200, 600),
        at(1100, 600),
        at(1100, 600),
        limits: narrow,
      );

      expect(view.center.x, 1250);
      expect(view.center.y, closeTo(600, 1e-6));
    });

    test('work without bounds too', () {
      final view = settle(
        viewAt(100, 100),
        at(-5000, -5000),
        at(-5000, -5000),
        limits: null,
      );

      expect(view.center, at(-5000, -5000));
    });
  });

  group('the central zone', () {
    // 800 × 360 seen and a zone of 0.5: 400 × 180, so 200 and 90 from the
    // centre.
    test('keeps the player and the dog inside it, whatever the delay', () {
      var view = viewAt(2000, 600);
      for (var i = 0; i < 60; i++) {
        view = follow.step(
          view: view,
          player: at(2000 + i * 20, 600),
          dog: at(2000 + i * 20 + 100, 600),
          bounds: bounds,
          dt: 1 / 60,
        );
        expect(
          (2000 + i * 20 - view.center.x).abs(),
          lessThanOrEqualTo(200 + 1e-9),
        );
        expect(
          (2000 + i * 20 + 100 - view.center.x).abs(),
          lessThanOrEqualTo(200 + 1e-9),
        );
      }
    });

    test('pulls the camera when the dog is too far from the point', () {
      // The player is at 1000 and the dog at 1380: the point is at 1095, but
      // the dog would be 285 px from the centre, so the camera goes to 1180,
      // the nearest centre that has the dog in the zone.
      final view = settle(viewAt(1000, 600), at(1000, 600), at(1380, 600));

      expect(view.center.x, closeTo(1180, 1e-6));
      expect((1000 - view.center.x).abs(), lessThanOrEqualTo(200));
      expect((1380 - view.center.x).abs(), lessThanOrEqualTo(200));
    });

    test('takes the middle when both cannot be in the zone', () {
      // 500 px apart: the zone is 400 px wide.
      final view = settle(viewAt(1000, 600), at(1000, 600), at(1500, 600));

      expect(view.center.x, closeTo(1250, 1e-6));
    });

    test('also works in the height of the zone', () {
      // The zone is 180 px high; the dog is 120 px below the player.
      final view = settle(viewAt(2000, 400), at(2000, 400), at(2000, 520));

      expect((400 - view.center.y).abs(), lessThanOrEqualTo(90 + 1e-9));
      expect((520 - view.center.y).abs(), lessThanOrEqualTo(90 + 1e-9));
    });

    test('is the part of what is seen that the rules say', () {
      const small = CameraFollow(
        CameraRules(
          zoom: 1,
          settleSeconds: 0.3,
          centralZoneFraction: 0.1,
          snapDp: 0.5,
          followerWeight: 0.25,
        ),
      );

      var view = viewAt(1000, 600);
      for (var i = 0; i < 300; i++) {
        view = small.step(
          view: view,
          player: at(1000, 600),
          dog: at(1060, 600),
          bounds: bounds,
          dt: 1 / 60,
        );
      }

      // A zone of 80 px wide: 40 px from the centre.
      expect((1060 - view.center.x).abs(), lessThanOrEqualTo(40 + 1e-9));
    });

    test('is respected when running with the dog 3 tiles behind', () {
      // Running is 5 tiles per second, 358 px per second on the screen, and
      // the dog is 3 tiles behind along the screen: 271 px.
      var view = viewAt(1500, 600);
      var x = 1500.0;
      var worst = 0.0;
      for (var i = 0; i < 360; i++) {
        x += 358 / 60;
        view = follow.step(
          view: view,
          player: at(x, 600),
          dog: at(x - 271, 600),
          bounds: bounds,
          dt: 1 / 60,
        );
        worst = math.max(
          worst,
          math.max((x - view.center.x).abs(), (x - 271 - view.center.x).abs()),
        );
      }

      expect(worst, lessThanOrEqualTo(200 + 1e-9));
    });
  });

  group('the start', () {
    test('is already on the point, with no run from anywhere else', () {
      final view = follow.start(
        width: 800,
        height: 360,
        player: at(3000, 600),
        dog: at(3100, 600),
        bounds: bounds,
      );

      expect(view.center, at(3025, 600));
      expect(view.width, 800);
      expect(view.height, 360);
    });

    test('is inside the limits when the player starts in a corner', () {
      final view = follow.start(
        width: 800,
        height: 360,
        player: at(200, 200),
        dog: at(250, 220),
        bounds: bounds,
      );

      // The point is (212.5, 205): the left limit holds x, y is free.
      expect(view.center, at(400, 205));
      expect(view.rect.left, 0);
    });

    test('has the player in the central zone', () {
      final view = follow.start(
        width: 800,
        height: 360,
        player: at(3000, 600),
        dog: at(3380, 600),
        bounds: bounds,
      );

      expect((3000 - view.center.x).abs(), lessThanOrEqualTo(200));
      expect((3380 - view.center.x).abs(), lessThanOrEqualTo(200));
    });

    test('works without bounds', () {
      final view = follow.start(
        width: 800,
        height: 360,
        player: at(-100, -100),
        dog: at(-100, -100),
        bounds: null,
      );

      expect(view.center, at(-100, -100));
    });
  });

  group('a change of the canvas', () {
    test('keeps the limits when it gets wider, with a step of no time', () {
      // The view touches the right limit at 800 px wide.
      final before = viewAt(6208 - 400, 600);
      final wider = before.copyWith(width: 840);

      final after = follow.step(
        view: wider,
        player: at(6000, 600),
        dog: at(6000, 600),
        bounds: bounds,
        dt: 0,
      );

      expect(after.rect.right, lessThanOrEqualTo(6208 + 1e-9));
      expect(after.center.x, closeTo(6208 - 420, 1e-9));
    });

    test('keeps the size of the view it is given', () {
      final after = follow.step(
        view: viewAt(3000, 600).copyWith(width: 840),
        player: at(3000, 600),
        dog: at(3000, 600),
        bounds: bounds,
        dt: 1 / 60,
      );

      expect(after.width, 840);
      expect(after.height, 360);
    });

    test('has a central zone that is the same part of what is seen', () {
      // A zone of 0.5 of 840 is 420: 210 from the centre.
      final wide = viewAt(1000, 600).copyWith(width: 840);
      final view = settle(wide, at(1000, 600), at(1400, 600));

      expect((1400 - view.center.x).abs(), lessThanOrEqualTo(210 + 1e-9));
    });
  });
}
