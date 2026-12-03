import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';

part 'screen_rect.freezed.dart';

/// A rectangle of the drawn map, aligned with the screen, in logical pixels.
@freezed
abstract class ScreenRect with _$ScreenRect {
  /// Creates the rectangle with the given sides.
  const factory ScreenRect({
    required double left,
    required double top,
    required double right,
    required double bottom,
  }) = _ScreenRect;

  const ScreenRect._();

  /// Width, in pixels.
  double get width => right - left;

  /// Height, in pixels.
  double get height => bottom - top;

  /// Whether [point] is inside the rectangle or on one of its sides.
  bool contains(ScreenPoint point) =>
      point.x >= left &&
      point.x <= right &&
      point.y >= top &&
      point.y <= bottom;
}
