import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/contact/domain/entities/contact_message.dart';
import 'package:athar_portfolio/features/contact/domain/usecases/send_contact_message.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_form_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ContactFormCubit extends Cubit<ContactFormState> {
  ContactFormCubit({required SendContactMessage sendContactMessage})
      : _sendContactMessage = sendContactMessage,
        super(const ContactFormEditing());

  final SendContactMessage _sendContactMessage;

  Future<void> submit({
    required String name,
    required String email,
    required String message,
    required String recipient,
  }) async {
    final contactMessage = ContactMessage(name: name, email: email, message: message);

    final errors = contactMessage.validate();
    if (errors.isNotEmpty) {
      emit(ContactFormInvalid(errors));
      return;
    }

    emit(const ContactFormSubmitting());

    final result = await _sendContactMessage(
      message: contactMessage,
      recipient: recipient,
    );

    switch (result) {
      case Success<void>():
        emit(const ContactFormHandedOff());
      case Failed<void>(:final failure):
        emit(ContactFormFailed(failure.userMessage));
    }
  }

  /// Clears validation errors as soon as the visitor edits a field again.
  void resetErrors() {
    if (state is ContactFormEditing) return;
    emit(const ContactFormEditing());
  }
}
