import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

/// The text of a map and a way to know which images of the app exist.
typedef MapFiles = ({String contents, bool Function(String) imageExists});

/// Reads the maps that come with the app, from `assets/tiles/`.
class AssetMapSource {
  /// Creates a source that reads from [bundle], or from the app bundle.
  AssetMapSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  /// Folder of the maps and of the images that they use, in the app bundle.
  static const String folder = 'assets/tiles';

  final AssetBundle _bundle;

  /// Reads the map called [fileName] and the list of assets of the app.
  ///
  /// The images are not loaded to know whether they exist: the list of assets
  /// says it. The paths of the images are the ones written in the map, which
  /// are relative to the folder of the maps (`../images/a.png` is fine).
  /// Throws if the map or the list of assets cannot be read.
  Future<MapFiles> read(String fileName) async {
    final contents = await _bundle.loadString('$folder/$fileName');
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    final assets = manifest.listAssets().toSet();
    return (
      contents: contents,
      imageExists: (String source) =>
          assets.contains(p.posix.normalize(p.posix.join(folder, source))),
    );
  }
}
