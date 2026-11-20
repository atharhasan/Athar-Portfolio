import 'package:athar_portfolio/features/contact/domain/entities/contact_message.dart';

sealed class ContactFormState {
  const ContactFormState();

  /// Field errors to render. Only [ContactFormInvalid] carries any.
  Map<ContactField, ContactValidationError> get errors =>
      const <ContactField, ContactValidationError>{};
}

final class ContactFormEditing extends ContactFormState {
  const ContactFormEditing();

  @override
  bool operator ==(Object other) => other is ContactFormEditing;

  @override
  int get hashCode => (ContactFormEditing).hashCode;
}

final class ContactFormInvalid extends ContactFormState {
  const ContactFormInvalid(this._errors);

  final Map<ContactField, ContactValidationError> _errors;

  @override
  Map<ContactField, ContactValidationError> get errors => _errors;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactFormInvalid && _mapEquals(other._errors, _errors));

  @override
  int get hashCode => Object.hashAll(<Object>[
        ContactFormInvalid,
        ..._errors.entries.map((entry) => Object.hash(entry.key, entry.value)),
      ]);

  static bool _mapEquals(
    Map<ContactField, ContactValidationError> a,
    Map<ContactField, ContactValidationError> b,
  ) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }
}

final class ContactFormSubmitting extends ContactFormState {
  const ContactFormSubmitting();

  @override
  bool operator ==(Object other) => other is ContactFormSubmitting;

  @override
  int get hashCode => (ContactFormSubmitting).hashCode;
}

/// The mail client opened with the message pre-filled.
final class ContactFormHandedOff extends ContactFormState {
  const ContactFormHandedOff();

  @override
  bool operator ==(Object other) => other is ContactFormHandedOff;

  @override
  int get hashCode => (ContactFormHandedOff).hashCode;
}

final class ContactFormFailed extends ContactFormState {
  const ContactFormFailed(this.message);

  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ContactFormFailed && other.message == message);

  @override
  int get hashCode => Object.hash(ContactFormFailed, message);
}
