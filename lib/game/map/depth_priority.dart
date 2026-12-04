import 'package:querencia/features/map/domain/entities/map_point.dart';

/// Priority of the ground: behind everything else.
const int groundPriority = -2;

/// Priority of what is drawn on the ground and below every object, such as the
/// marker of a destination: just above the ground.
///
/// The priority of an object is never below 0 (its base is at 0 or lower on
/// the screen), so this one is always below.
const int markerPriority = -1;

/// How many orders fit under one step of height.
const int _orderRange = 65536;

/// How many steps of height there are in one tile.
const int _stepsPerTile = 1000;

/// Drawing priority of an object whose base is at [base].
///
/// The nearer to the camera, the higher `x + y` of the base (lower on the
/// screen), so the higher the priority. The height decides first; on a tie,
/// [order] decides, always the same way: the position of the object in the
/// layer of objects, and the test object takes the last one so it stays in
/// front. [order] must be below 65536.
int depthPriority({required MapPoint base, required int order}) =>
    ((base.x + base.y) * _stepsPerTile).round() * _orderRange + order;
