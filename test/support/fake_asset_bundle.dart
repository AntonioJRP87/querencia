import 'dart:convert';

import 'package:flutter/services.dart';

/// An asset bundle that serves the texts it is given, by asset path, and
/// fails for any other path.
class FakeAssetBundle extends CachingAssetBundle {
  /// Creates a bundle that serves [texts].
  FakeAssetBundle(this.texts);

  /// Text of each asset, by path.
  final Map<String, String> texts;

  /// Paths that were asked for, in order.
  final List<String> requested = [];

  @override
  Future<ByteData> load(String key) async {
    requested.add(key);
    final text = texts[key];
    if (text == null) throw Exception('Unable to load asset: $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }
}
