import 'package:fpdart/fpdart.dart';
import 'package:querencia/core/errors/failure.dart';
import 'package:querencia/features/map/domain/entities/map_document.dart';
import 'package:querencia/features/map/domain/entities/map_rules.dart';

/// Gives access to the rules of the maps and to the maps themselves.
///
/// A file that cannot be read, or that has something wrong in it, comes back
/// as a `DesignDataFailure` with the issues of that file.
abstract interface class MapRepository {
  /// Reads the rules of the map (`map_rules.json`).
  Future<Either<Failure, MapRules>> loadRules();

  /// Reads the map called [fileName] and says what it contains, without
  /// judging it.
  Future<Either<Failure, MapDocument>> loadDocument(String fileName);
}
