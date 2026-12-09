import 'package:equatable/equatable.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

/// What a hen is doing.
enum HenActivity {
  /// Standing still.
  rest,

  /// Walking in a straight line to a spot.
  walk,

  /// Pecking at the ground.
  eat,
}

/// What a hen does now: its [activity] and, if it walks, the [target] spot.
class HenAction extends Equatable {
  /// Creates the action.
  const HenAction(this.activity, {this.target});

  /// The activity.
  final HenActivity activity;

  /// The spot it walks to; null unless it walks.
  final MapPoint? target;

  @override
  List<Object?> get props => [activity, target];
}
