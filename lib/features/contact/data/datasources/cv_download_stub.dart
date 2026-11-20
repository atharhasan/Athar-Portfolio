import 'package:athar_portfolio/core/error/exceptions.dart';

Future<void> download(Uri uri, String filename) async {
  throw const LaunchException('Bundled CV downloads are available on web only');
}
