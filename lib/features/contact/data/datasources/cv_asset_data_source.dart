import 'package:flutter/services.dart';

/// Checks whether the CV PDF was actually bundled.
///
/// The download button stays hidden until the file is dropped into
/// `assets/docs/`, so the portfolio never offers a broken action.
abstract interface class CvAssetDataSource {
  Future<bool> exists(String assetPath);
}

class BundleCvAssetDataSource implements CvAssetDataSource {
  const BundleCvAssetDataSource({required AssetBundle bundle}) : _bundle = bundle;

  final AssetBundle _bundle;

  @override
  Future<bool> exists(String assetPath) async {
    if (assetPath.trim().isEmpty) return false;

    // The manifest is consulted instead of loading the file: on web a missing
    // asset would otherwise cost a 404 round-trip and a console warning on
    // every visit.
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
      return manifest.listAssets().contains(assetPath);
    } catch (_) {
      // No manifest (some test bundles): fall back to attempting the load.
      try {
        await _bundle.load(assetPath);
        return true;
      } catch (_) {
        // A missing asset is an expected state here, not an error to surface.
        return false;
      }
    }
  }
}
