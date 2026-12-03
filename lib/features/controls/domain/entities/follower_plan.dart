import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/map/domain/entities/map_point.dart';

part 'follower_plan.freezed.dart';

/// What the test dog does next, to stay with the player.
@freezed
sealed class FollowerPlan with _$FollowerPlan {
  /// The dog is where it should be: it stays.
  const factory FollowerPlan.stay() = FollowerStay;

  /// The dog goes to [goal], a place where it fits.
  const factory FollowerPlan.goTo(MapPoint goal) = FollowerGoTo;
}
