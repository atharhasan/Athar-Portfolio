import 'package:athar_portfolio/features/contact/data/utils/mailto_builder.dart';
import 'package:athar_portfolio/features/contact/domain/entities/contact_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const message = ContactMessage(
    name: 'Ada Lovelace',
    email: 'ada@analytical.dev',
    message: 'Can we talk about a Flutter build?',
  );

  test('addresses the recipient with the mailto scheme', () {
    final uri = MailtoBuilder.build(recipient: 'athar_h12@yahoo.com', message: message);

    expect(uri.scheme, 'mailto');
    expect(uri.path, 'athar_h12@yahoo.com');
  });

  test('percent-encodes the subject and body instead of using "+"', () {
    final uri = MailtoBuilder.build(recipient: 'athar_h12@yahoo.com', message: message);

    expect(uri.query, contains('subject=Portfolio%20enquiry%20from%20Ada%20Lovelace'));
    expect(uri.query, isNot(contains('+')));
    expect(uri.query, contains('body='));
  });

  test('carries the sender details in the body so replies have an address', () {
    final uri = MailtoBuilder.build(recipient: 'athar_h12@yahoo.com', message: message);
    final body = Uri.decodeComponent(uri.query.split('body=').last);

    expect(body, contains('Can we talk about a Flutter build?'));
    expect(body, contains('ada@analytical.dev'));
  });

  test('trims surrounding whitespace from the recipient', () {
    final uri = MailtoBuilder.build(recipient: '  athar_h12@yahoo.com ', message: message);

    expect(uri.path, 'athar_h12@yahoo.com');
  });
}
