import 'package:flutter/services.dart';
import 'package:querencia/features/design_data/domain/entities/design_collection.dart';

/// Reads the design data and schema texts from the app bundle.
class AssetDesignDataSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  AssetDesignDataSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const String _dataFolder = 'assets/data';

  final AssetBundle _bundle;

  /// Bundle path of the data file of [collection].
  static String dataPath(DesignCollection collection) =>
      '$_dataFolder/${collection.fileName}';

  /// Bundle path of the schema file of [collection].
  static String schemaPath(DesignCollection collection) =>
      '$_dataFolder/schemas/${collection.schemaFileName}';

  /// Text of the data file of [collection]. Throws if it cannot be read.
  Future<String> readData(DesignCollection collection) =>
      _bundle.loadString(dataPath(collection));

  /// Text of the schema of [collection]. Throws if it cannot be read.
  Future<String> readSchema(DesignCollection collection) =>
      _bundle.loadString(schemaPath(collection));
}
