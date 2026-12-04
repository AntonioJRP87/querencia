import 'package:equatable/equatable.dart';
import 'package:querencia/features/controls/domain/entities/action_candidate.dart';

/// What the player did with the action button: the [actionId] of the action
/// (the one of the [target], or the one of "use" if there was none) and the
/// [target] that was seen when the finger went down.
class ActionPressed extends Equatable {
  /// Creates the press.
  const ActionPressed({required this.actionId, this.target});

  /// The id of the action, as in the rules.
  final String actionId;

  /// The object that the action is on; null for "use" with nothing in front.
  final ActionCandidate? target;

  @override
  List<Object?> get props => [actionId, target];
}
