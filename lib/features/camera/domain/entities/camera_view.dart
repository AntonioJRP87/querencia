import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/screen_point.dart';
import 'package:querencia/features/map/domain/entities/screen_rect.dart';

part 'camera_view.freezed.dart';

/// What the camera shows: the point of the drawn map at the middle of the
/// canvas and how much of the map fits in it, all in logical pixels of the
/// map (not of the canvas: the zoom already counts).
@freezed
abstract class CameraView with _$CameraView {
  /// Creates a view around [center], [width] × [height] pixels of the map
  /// big.
  const factory CameraView({
    required ScreenPoint center,
    required double width,
    required double height,
  }) = _CameraView;

  /// Creates the view of a canvas of [canvasWidth] × [canvasHeight] logical
  /// pixels seen with [zoom]: the more zoom, the less of the map it shows.
  factory CameraView.forCanvas({
    required ScreenPoint center,
    required double canvasWidth,
    required double canvasHeight,
    required double zoom,
  }) => CameraView(
    center: center,
    width: canvasWidth / zoom,
    height: canvasHeight / zoom,
  );

  const CameraView._();

  /// Half of the width, in pixels of the map.
  double get halfWidth => width / 2;

  /// Half of the height, in pixels of the map.
  double get halfHeight => height / 2;

  /// The rectangle of the map that is seen.
  ScreenRect get rect => ScreenRect(
    left: center.x - halfWidth,
    top: center.y - halfHeight,
    right: center.x + halfWidth,
    bottom: center.y + halfHeight,
  );
}
