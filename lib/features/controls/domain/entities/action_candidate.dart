import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:querencia/features/controls/domain/entities/action_rules.dart';
import 'package:querencia/features/controls/domain/entities/footprint.dart';

part 'action_candidate.freezed.dart';

/// Something that the action button could act on: an object of the map that
/// has an action, or the dog.
@freezed
abstract class ActionCandidate with _$ActionCandidate {
  /// Creates a candidate. [id] tells it apart from the others (the number of
  /// its object in the map, or `dog`); [depth] is how low its base is on the
  /// screen, so that the lower one wins a tie.
  const factory ActionCandidate({
    required String id,
    required ActionDefinition definition,
    required Footprint footprint,
    required double depth,
  }) = _ActionCandidate;
}
