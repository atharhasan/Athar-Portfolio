import 'package:athar_portfolio/core/error/exceptions.dart';
import 'package:url_launcher/url_launcher.dart';

import 'cv_download_stub.dart'
    if (dart.library.js_interop) 'cv_download_web.dart' as cv_download;

/// The only place in the app that talks to `url_launcher`.
abstract interface class LinkLauncherDataSource {
  /// Throws [LaunchException] when the platform refuses to handle the URI.
  Future<void> open(Uri uri, {bool newTab = false});

  /// Downloads a same-origin bundled file with a visitor-friendly filename.
  Future<void> download(Uri uri, {required String filename});
}

class UrlLauncherDataSource implements LinkLauncherDataSource {
  const UrlLauncherDataSource();

  @override
  Future<void> open(Uri uri, {bool newTab = false}) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
        webOnlyWindowName: newTab ? '_blank' : null,
      );
      if (!launched) {
        throw LaunchException('No installed app can open $uri');
      }
    } on LaunchException {
      rethrow;
    } catch (error) {
      throw LaunchException('Failed to open $uri: $error');
    }
  }

  @override
  Future<void> download(Uri uri, {required String filename}) async {
    try {
      await cv_download.download(uri, filename);
    } on LaunchException {
      rethrow;
    } catch (error) {
      throw LaunchException('Failed to download $uri: $error');
    }
  }
}
