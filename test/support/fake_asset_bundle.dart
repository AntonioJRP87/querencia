import 'dart:convert';

import 'package:flutter/services.dart';

/// An asset bundle that serves the texts it is given, by asset path, and
/// fails for any other path.
class FakeAssetBundle extends CachingAssetBundle {
  /// Creates a bundle that serves [texts] and, if given, the [binary] files.
  FakeAssetBundle(this.texts, {this.binary = const {}});

  /// A bundle that serves [texts] and lists [assets] as the assets of the app,
  /// in the manifest that Flutter keeps to know which exist.
  factory FakeAssetBundle.withManifest(
    Map<String, String> texts,
    List<String> assets,
  ) => FakeAssetBundle(
    texts,
    binary: {'AssetManifest.bin': manifestOf(assets)},
  );

  /// Text of each asset, by path.
  final Map<String, String> texts;

  /// Content of each binary asset, by path.
  final Map<String, ByteData> binary;

  /// Paths that were asked for, in order.
  final List<String> requested = [];

  /// The binary manifest of an app that has [assets].
  static ByteData manifestOf(List<String> assets) =>
      const StandardMessageCodec().encodeMessage({
        for (final asset in assets)
          asset: [
            {'asset': asset},
          ],
      })!;

  @override
  Future<ByteData> load(String key) async {
    requested.add(key);
    final bytes = binary[key];
    if (bytes != null) return bytes;
    final text = texts[key];
    if (text == null) throw Exception('Unable to load asset: $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }
}
