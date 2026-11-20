import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// An [AssetBundle] backed by an in-memory map, so data-layer tests never
/// touch the real bundle.
class FakeAssetBundle extends CachingAssetBundle {
  FakeAssetBundle(this.payloads);

  /// Asset key → file contents. A missing key behaves like a missing asset.
  final Map<String, String> payloads;

  @override
  Future<ByteData> load(String key) async {
    final payload = payloads[key];
    if (payload == null) {
      throw FlutterError('Unable to load asset: $key');
    }
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(payload)));
  }
}
