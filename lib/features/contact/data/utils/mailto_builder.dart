import 'package:athar_portfolio/features/contact/domain/entities/contact_message.dart';

/// Builds the `mailto:` URI that pre-fills the visitor's mail client.
///
/// Query parameters are percent-encoded by hand: `Uri(queryParameters: …)`
/// encodes spaces as `+`, which several desktop mail clients render literally.
abstract final class MailtoBuilder {
  static Uri build({
    required String recipient,
    required ContactMessage message,
  }) {
    final subject = 'Portfolio enquiry from ${message.name.trim()}';
    final body = '${message.message.trim()}\n\n'
        '—\n'
        'Name: ${message.name.trim()}\n'
        'Reply to: ${message.email.trim()}\n'
        'Sent from atharhasan.dev portfolio';

    final query = 'subject=${Uri.encodeComponent(subject)}'
        '&body=${Uri.encodeComponent(body)}';

    return Uri(scheme: 'mailto', path: recipient.trim(), query: query);
  }
}
