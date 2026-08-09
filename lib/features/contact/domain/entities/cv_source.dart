/// Where the downloadable CV can be found.
///
/// Two candidates because platforms differ: a web build can serve the bundled
/// asset directly, while Android needs an externally hosted copy.
class CvSource {
  const CvSource({required this.assetPath, required this.externalUrl});

  final String assetPath;
  final String externalUrl;

  bool get hasExternalUrl => externalUrl.trim().isNotEmpty;

  bool get hasAsset => assetPath.trim().isNotEmpty;
}
