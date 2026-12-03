import 'package:querencia/features/map/domain/entities/screen_point.dart';

/// Share of the canvas that the map may use, so it does not touch the edges.
const double _fillShare = 0.95;

/// The zoom and the centre that show a whole map in the canvas.
class CameraFit {
  /// Creates a fit with [zoom] and [center] (in logical pixels of the map).
  const CameraFit({required this.zoom, required this.center});

  /// One factor for both axes, so the map is never deformed.
  final double zoom;

  /// The point of the drawn map that goes to the middle of the canvas.
  final ScreenPoint center;
}

/// Zoom and centre so that a map of [widthInTiles] × [heightInTiles] fits whole
/// in a canvas of [canvasWidth] × [canvasHeight].
///
/// The drawn map is a rhombus inside a box `(w + h) · tileWidth / 2` wide and
/// `(w + h) · tileHeight / 2` high. If the canvas has no size yet, or the map
/// is empty, the zoom is 1.
CameraFit fitMap({
  required double canvasWidth,
  required double canvasHeight,
  required int widthInTiles,
  required int heightInTiles,
  required double tileWidth,
  required double tileHeight,
}) {
  final tiles = widthInTiles + heightInTiles;
  final boxWidth = tiles * tileWidth / 2;
  final boxHeight = tiles * tileHeight / 2;
  final center = ScreenPoint(x: boxWidth / 2, y: boxHeight / 2);

  if (canvasWidth <= 0 || canvasHeight <= 0 || boxWidth <= 0) {
    return CameraFit(zoom: 1, center: center);
  }
  final zoomForWidth = canvasWidth / boxWidth;
  final zoomForHeight = canvasHeight / boxHeight;
  final zoom =
      (zoomForWidth < zoomForHeight ? zoomForWidth : zoomForHeight) *
      _fillShare;
  return CameraFit(zoom: zoom, center: center);
}
