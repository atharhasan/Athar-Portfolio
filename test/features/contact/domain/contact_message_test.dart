import 'package:athar_portfolio/features/contact/domain/entities/contact_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ContactMessage message({
    String name = 'Ada Lovelace',
    String email = 'ada@analytical.dev',
    String text = 'I would like to discuss a Flutter project.',
  }) =>
      ContactMessage(name: name, email: email, message: text);

  test('accepts a complete message', () {
    expect(message().validate(), isEmpty);
    expect(message().isValid, isTrue);
  });

  test('rejects a blank name', () {
    expect(
      message(name: '   ').validate()[ContactField.name],
      ContactValidationError.empty,
    );
  });

  test('rejects a missing email', () {
    expect(
      message(email: '').validate()[ContactField.email],
      ContactValidationError.empty,
    );
  });

  test('rejects a malformed email', () {
    expect(
      message(email: 'ada@@dev').validate()[ContactField.email],
      ContactValidationError.invalidEmail,
    );
  });

  test('rejects a message shorter than the minimum', () {
    expect(
      message(text: 'hi').validate()[ContactField.message],
      ContactValidationError.tooShort,
    );
  });

  test('rejects a whitespace-only message', () {
    expect(
      message(text: '        ').validate()[ContactField.message],
      ContactValidationError.empty,
    );
  });
}
