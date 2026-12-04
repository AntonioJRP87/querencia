import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/controls/domain/entities/action_candidate.dart';

part 'target_state.freezed.dart';

/// What the search of the target remembers from one step to the next: which
/// candidate is the target and how long ago it last changed.
@freezed
abstract class TargetState with _$TargetState {
  /// Creates the state: [currentId] is null if there is no target.
  const factory TargetState({
    required Duration sinceChange,
    String? currentId,
  }) = _TargetState;

  /// The state at the start: no target, and ready to change at once, as if the
  /// last change had been [minSwitch] ago.
  factory TargetState.initial(Duration minSwitch) =>
      TargetState(sinceChange: minSwitch);

  const TargetState._();
}

/// The answer of a search: the new [state] and the [target], null if there is
/// none.
@freezed
abstract class ActionTargetResult with _$ActionTargetResult {
  /// Creates the answer.
  const factory ActionTargetResult({
    required TargetState state,
    ActionCandidate? target,
  }) = _ActionTargetResult;
}
