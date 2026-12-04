import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';
import 'package:querencia/features/map/domain/entities/walkable_area.dart';

part 'camera_bounds.freezed.dart';

/// The rectangle that the camera cannot show beyond: the walkable zone of the
/// map with the margin of the rules around it.
///
/// The margin is the border of the map that the camera may show. The rules
/// make it wide enough for objects at the edge of the zone to be seen whole,
/// and the validator of the map makes sure that the rectangle is inside what
/// is drawn, so that the camera never shows what is not.
@freezed
abstract class CameraBounds with _$CameraBounds {
  /// Creates the bounds from their [rect], in pixels of the map.
  const factory CameraBounds(ScreenRect rect) = _CameraBounds;

  /// Creates the bounds of [zone]: the rectangle of the zone with the margin
  /// of [rules] around it (one at the sides and one above and below).
  factory CameraBounds.forZone(WalkableArea zone, MapRules rules) {
    final side = rules.cameraMarginPx;
    final height = rules.cameraMarginVerticalPx;
    final rect = zone.screenRect;
    return CameraBounds(
      ScreenRect(
        left: rect.left - side,
        top: rect.top - height,
        right: rect.right + side,
        bottom: rect.bottom + height,
      ),
    );
  }

  const CameraBounds._();

  /// [center] moved, if it needs it, so that a view with [halfWidth] and
  /// [halfHeight] around it does not go beyond the bounds: the camera stops
  /// when the **edge of what is seen** reaches a side, not when its centre
  /// does.
  ///
  /// On an axis where the view is bigger than the bounds it cannot fit, so it
  /// is centred in them.
  ScreenPoint clamp(ScreenPoint center, double halfWidth, double halfHeight) =>
      ScreenPoint(
        x: _limit(center.x, rect.left, rect.right, halfWidth),
        y: _limit(center.y, rect.top, rect.bottom, halfHeight),
      );

  double _limit(double value, double from, double to, double half) {
    final low = from + half;
    final high = to - half;
    if (high <= low) return (from + to) / 2;
    return value.clamp(low, high);
  }
}
