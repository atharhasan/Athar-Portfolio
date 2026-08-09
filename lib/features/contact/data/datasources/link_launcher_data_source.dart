import 'package:athar_portfolio/core/error/exceptions.dart';
import 'package:url_launcher/url_launcher.dart';

/// The only place in the app that talks to `url_launcher`.
abstract interface class LinkLauncherDataSource {
  /// Throws [LaunchException] when the platform refuses to handle the URI.
  Future<void> open(Uri uri, {bool newTab = false});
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
}
