import 'package:freezed_annotation/freezed_annotation.dart';

part 'screen_point.freezed.dart';

/// A point of the drawn map, in logical pixels: where it is seen once the map
/// is projected in isometric view.
@freezed
abstract class ScreenPoint with _$ScreenPoint {
  /// Creates the point `(x, y)`, in logical pixels.
  const factory ScreenPoint({required double x, required double y}) =
      _ScreenPoint;
}
