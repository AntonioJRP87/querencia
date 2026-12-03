import 'dart:math' as math;

import 'package:querencia/features/camera/domain/entities/camera_rules.dart';
import 'package:querencia/features/camera/domain/entities/camera_view.dart';
import 'package:querencia/features/camera/domain/services/camera_bounds.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';

/// How the camera follows the player and the dog.
///
/// Every step it goes towards a point between the two, weighted by the rules
/// (by default 75 % the player and 25 % the dog), with a delay. Then two
/// limits are applied, the second above the first:
///
/// 1. The player and the dog have to be inside the central zone of what is
///    seen. It is a hard limit, not something that the delay is expected to
///    keep: with the dog three tiles away it would not be enough.
/// 2. What is seen has to be inside the bounds of the camera. If the two
///    limits meet (the player at the edge of the map), this one wins.
///
/// It works with positions in pixels of the map and the time of each step
/// (`dt`) that it is given; it does not read any clock.
class CameraFollow {
  /// Creates the follower with the rules of the camera.
  const CameraFollow(this._rules);

  final CameraRules _rules;

  /// The view at the start: already on its point, with no way to run from
  /// anywhere else, for a canvas that shows [width] × [height] pixels of the
  /// map.
  CameraView start({
    required double width,
    required double height,
    required ScreenPoint player,
    required ScreenPoint dog,
    required CameraBounds? bounds,
  }) {
    final view = CameraView(
      center: _target(player, dog),
      width: width,
      height: height,
    );
    return view.copyWith(center: _limited(view, player, dog, bounds));
  }

  /// The view after [dt] seconds, from [view], with the player and the dog at
  /// [player] and [dog].
  ///
  /// The size of the view is the one it already has, so a change of the
  /// canvas is a new size in [view]; with a [dt] of 0 (or less) the camera
  /// does not move towards anything and only the limits are applied again.
  CameraView step({
    required CameraView view,
    required ScreenPoint player,
    required ScreenPoint dog,
    required CameraBounds? bounds,
    required double dt,
  }) {
    final target = _target(player, dog);
    var center = view.center;

    if (dt > 0) {
      // The time to cover 98 % of the way is four time constants.
      final constant = _rules.settleSeconds / 4;
      final share = 1 - math.exp(-dt / constant);
      center = ScreenPoint(
        x: center.x + (target.x - center.x) * share,
        y: center.y + (target.y - center.y) * share,
      );
      final dx = target.x - center.x;
      final dy = target.y - center.y;
      if (math.sqrt(dx * dx + dy * dy) < _rules.snapDp) center = target;
    }

    final moved = view.copyWith(center: center);
    return moved.copyWith(center: _limited(moved, player, dog, bounds));
  }

  /// The point that the camera goes to: the weighted one.
  ScreenPoint _target(ScreenPoint player, ScreenPoint dog) {
    final weight = _rules.followerWeight;
    return ScreenPoint(
      x: player.x * (1 - weight) + dog.x * weight,
      y: player.y * (1 - weight) + dog.y * weight,
    );
  }

  /// The centre of [view] with the central zone and then the bounds applied.
  ScreenPoint _limited(
    CameraView view,
    ScreenPoint player,
    ScreenPoint dog,
    CameraBounds? bounds,
  ) {
    final zoneHalfWidth = view.width * _rules.centralZoneFraction / 2;
    final zoneHalfHeight = view.height * _rules.centralZoneFraction / 2;
    final inZone = ScreenPoint(
      x: _keepBoth(view.center.x, player.x, dog.x, zoneHalfWidth),
      y: _keepBoth(view.center.y, player.y, dog.y, zoneHalfHeight),
    );
    return bounds == null
        ? inZone
        : bounds.clamp(inZone, view.halfWidth, view.halfHeight);
  }

  /// [center] moved, if it needs it, to the nearest value that is no further
  /// than [half] from both [a] and [b]. If they are too far apart for that,
  /// the middle between them.
  double _keepBoth(double center, double a, double b, double half) {
    final low = math.max(a, b) - half;
    final high = math.min(a, b) + half;
    if (low > high) return (low + high) / 2;
    return center.clamp(low, high);
  }
}
