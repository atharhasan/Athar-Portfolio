import 'package:athar_portfolio/core/error/failures.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/contact/domain/entities/contact_message.dart';
import 'package:athar_portfolio/features/contact/domain/usecases/send_contact_message.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_form_cubit.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_form_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSendContactMessage extends Mock implements SendContactMessage {}

void main() {
  late _MockSendContactMessage sendContactMessage;

  const recipient = 'athar_h12@yahoo.com';

  setUpAll(() {
    registerFallbackValue(
      const ContactMessage(name: '', email: '', message: ''),
    );
  });

  setUp(() => sendContactMessage = _MockSendContactMessage());

  blocTest<ContactFormCubit, ContactFormState>(
    'emits invalid with per-field errors and never calls the use case',
    build: () => ContactFormCubit(sendContactMessage: sendContactMessage),
    act: (cubit) => cubit.submit(
      name: '',
      email: 'not-an-email',
      message: 'short',
      recipient: recipient,
    ),
    expect: () => <ContactFormState>[
      const ContactFormInvalid(<ContactField, ContactValidationError>{
        ContactField.name: ContactValidationError.empty,
        ContactField.email: ContactValidationError.invalidEmail,
        ContactField.message: ContactValidationError.tooShort,
      }),
    ],
    verify: (_) => verifyNever(
      () => sendContactMessage(
        message: any(named: 'message'),
        recipient: any(named: 'recipient'),
      ),
    ),
  );

  blocTest<ContactFormCubit, ContactFormState>(
    'emits [submitting, handed off] when the mail client opens',
    setUp: () {
      when(
        () => sendContactMessage(
          message: any(named: 'message'),
          recipient: any(named: 'recipient'),
        ),
      ).thenAnswer((_) async => const Success<void>(null));
    },
    build: () => ContactFormCubit(sendContactMessage: sendContactMessage),
    act: (cubit) => cubit.submit(
      name: 'Ada Lovelace',
      email: 'ada@analytical.dev',
      message: 'Can we talk about a Flutter build?',
      recipient: recipient,
    ),
    expect: () => <ContactFormState>[
      const ContactFormSubmitting(),
      const ContactFormHandedOff(),
    ],
  );

  blocTest<ContactFormCubit, ContactFormState>(
    'emits [submitting, failed] with the user-facing message on failure',
    setUp: () {
      when(
        () => sendContactMessage(
          message: any(named: 'message'),
          recipient: any(named: 'recipient'),
        ),
      ).thenAnswer(
        (_) async => const Failed<void>(LinkLaunchFailure('no mail app')),
      );
    },
    build: () => ContactFormCubit(sendContactMessage: sendContactMessage),
    act: (cubit) => cubit.submit(
      name: 'Ada Lovelace',
      email: 'ada@analytical.dev',
      message: 'Can we talk about a Flutter build?',
      recipient: recipient,
    ),
    expect: () => <ContactFormState>[
      const ContactFormSubmitting(),
      ContactFormFailed(const LinkLaunchFailure('no mail app').userMessage),
    ],
  );

  blocTest<ContactFormCubit, ContactFormState>(
    'clears validation errors when the visitor edits again',
    build: () => ContactFormCubit(sendContactMessage: sendContactMessage),
    seed: () => const ContactFormInvalid(<ContactField, ContactValidationError>{
      ContactField.name: ContactValidationError.empty,
    }),
    act: (cubit) => cubit.resetErrors(),
    expect: () => <ContactFormState>[const ContactFormEditing()],
  );
}
