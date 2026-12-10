import 'package:querencia/core/errors/failure.dart';

/// What is wrong with the art of an animal.
enum AnimalArtProblem {
  /// The animal is not in `animal_art.json`.
  notDeclared,

  /// An atlas or a JSON file is missing.
  missingFile,

  /// The JSON is not JSON, or does not have the fields it must have.
  invalidJson,

  /// The JSON is not of the format `1`.
  wrongFormat,

  /// An animation of the animal is not in the model.
  missingAnimation,

  /// The model does not have the eight directions, or a direction has a
  /// different number of frames from the others.
  wrongDirections,

  /// The frames per second of the model are not the ones of the rules.
  wrongFps,

  /// An atlas is there but its PNG cannot be decoded.
  undecodable,
}

/// The art of an animal cannot be used. It is an error of configuration, not
/// of the player: it names the [model] (or the animal) and says what is wrong
/// so that the team can fix it.
class AnimalArtFailure extends Failure {
  /// Creates the failure for [model].
  const AnimalArtFailure(this.problem, this.model, this.detail)
    : super('Art of an animal');

  /// What is wrong.
  final AnimalArtProblem problem;

  /// The model, or the animal when the model is not known.
  final String model;

  /// What is wrong, in words.
  final String detail;

  @override
  String get message => 'Art of $model: $detail';

  @override
  List<Object?> get props => [problem, model, detail];
}
