import 'package:web/web.dart' as web;

Future<void> download(Uri uri, String filename) async {
  final anchor = web.HTMLAnchorElement()
    ..href = uri.toString()
    ..download = filename;
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
}
