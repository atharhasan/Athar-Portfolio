/// Fields of the contact form.
enum ContactField { name, email, message }

/// Why a field is invalid. The presentation layer turns these into copy.
enum ContactValidationError { empty, invalidEmail, tooShort }

/// A message a visitor wants to send. Validation lives here — it is a rule
/// about the data, not about the widgets that collect it.
class ContactMessage {
  const ContactMessage({
    required this.name,
    required this.email,
    required this.message,
  });

  static const int minMessageLength = 10;
  static final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  final String name;
  final String email;
  final String message;

  /// Empty when the message is ready to send.
  Map<ContactField, ContactValidationError> validate() {
    final errors = <ContactField, ContactValidationError>{};

    if (name.trim().isEmpty) {
      errors[ContactField.name] = ContactValidationError.empty;
    }

    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) {
      errors[ContactField.email] = ContactValidationError.empty;
    } else if (!_emailPattern.hasMatch(trimmedEmail)) {
      errors[ContactField.email] = ContactValidationError.invalidEmail;
    }

    final trimmedMessage = message.trim();
    if (trimmedMessage.isEmpty) {
      errors[ContactField.message] = ContactValidationError.empty;
    } else if (trimmedMessage.length < minMessageLength) {
      errors[ContactField.message] = ContactValidationError.tooShort;
    }

    return errors;
  }

  bool get isValid => validate().isEmpty;
}
