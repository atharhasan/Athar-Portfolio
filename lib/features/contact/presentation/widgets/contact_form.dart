import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/widgets/glass_card.dart';
import 'package:athar_portfolio/core/widgets/gradient_button.dart';
import 'package:athar_portfolio/features/contact/domain/entities/contact_message.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_form_cubit.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_form_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Validated message form. Submitting opens the visitor's own mail client with
/// everything pre-filled — no backend, no third-party keys, nothing to leak.
class ContactForm extends StatefulWidget {
  const ContactForm({required this.recipient, super.key});

  final String recipient;

  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  // Controllers and focus nodes are created here, never in build().
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _messageFocus = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _messageFocus.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ContactFormCubit>().submit(
          name: _nameController.text,
          email: _emailController.text,
          message: _messageController.text,
          recipient: widget.recipient,
        );
  }

  static String _errorText(ContactField field, ContactValidationError error) {
    return switch ((field, error)) {
      (ContactField.name, _) => 'Tell me who you are',
      (ContactField.email, ContactValidationError.empty) => 'I need an address to reply to',
      (ContactField.email, _) => "That email doesn't look right",
      (ContactField.message, ContactValidationError.tooShort) =>
        'A little more detail, please (${ContactMessage.minMessageLength}+ characters)',
      (ContactField.message, _) => 'Write a short message',
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ContactFormCubit, ContactFormState>(
      listener: (context, state) {
        if (state is ContactFormFailed) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        if (state is ContactFormHandedOff) {
          return _HandedOffCard(
            onReset: () {
              _nameController.clear();
              _emailController.clear();
              _messageController.clear();
              context.read<ContactFormCubit>().resetErrors();
            },
          );
        }

        final errors = state.errors;
        final submitting = state is ContactFormSubmitting;

        final form = GlassCard(
          strong: true,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _FormField(
                controller: _nameController,
                focusNode: _nameFocus,
                label: 'Your name',
                hint: 'Ada Lovelace',
                icon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.next,
                errorText: errors[ContactField.name] == null
                    ? null
                    : _errorText(ContactField.name, errors[ContactField.name]!),
                onChanged: () => context.read<ContactFormCubit>().resetErrors(),
                onSubmitted: () => _emailFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),
              _FormField(
                controller: _emailController,
                focusNode: _emailFocus,
                label: 'Your email',
                hint: 'you@company.com',
                icon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                errorText: errors[ContactField.email] == null
                    ? null
                    : _errorText(ContactField.email, errors[ContactField.email]!),
                onChanged: () => context.read<ContactFormCubit>().resetErrors(),
                onSubmitted: () => _messageFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),
              _FormField(
                controller: _messageController,
                focusNode: _messageFocus,
                label: 'Message',
                hint: 'Tell me about the product you want to ship…',
                icon: Icons.chat_bubble_outline_rounded,
                maxLines: 5,
                errorText: errors[ContactField.message] == null
                    ? null
                    : _errorText(ContactField.message, errors[ContactField.message]!),
                onChanged: () => context.read<ContactFormCubit>().resetErrors(),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (submitting)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else
                GradientButton(
                  label: 'Open mail & send',
                  icon: Icons.send_rounded,
                  expand: true,
                  onPressed: _submit,
                ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Opens your mail app with the message ready — nothing is stored or sent anywhere else.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.palette.textMuted,
                      fontSize: 11,
                    ),
              ),
            ],
          ),
        );

        // A quick shake is the fastest way to say "look again" without moving
        // the visitor's eyes off the fields.
        return form.animate(target: state is ContactFormInvalid ? 1 : 0).shakeX(
              hz: 4,
              amount: 3,
              duration: AppDurations.medium,
            );
      },
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.hint,
    required this.icon,
    required this.onChanged,
    this.errorText,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final String hint;
  final IconData icon;
  final String? errorText;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final VoidCallback onChanged;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return TextField(
      controller: controller,
      focusNode: focusNode,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: (_) => onChanged(),
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: palette.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        prefixIcon: Padding(
          padding: EdgeInsets.only(bottom: maxLines > 1 ? (maxLines - 1) * 20.0 : 0),
          child: Icon(icon, size: 18, color: palette.textMuted),
        ),
        filled: true,
        fillColor: palette.glassFill,
        labelStyle: TextStyle(color: palette.textMuted),
        hintStyle: TextStyle(color: palette.textMuted.withValues(alpha: 0.6)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: palette.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: palette.cyan, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: palette.magenta),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: palette.magenta, width: 1.6),
        ),
      ),
    );
  }
}

class _HandedOffCard extends StatelessWidget {
  const _HandedOffCard({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return GlassCard(
      strong: true,
      accent: palette.mint,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: <Widget>[
          Icon(Icons.mark_email_read_rounded, size: 40, color: palette.mint),
          const SizedBox(height: AppSpacing.md),
          Text('Your mail app is opening', style: textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'The message is pre-filled and addressed. Hit send there and it lands straight in my inbox.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          GradientButton(
            label: 'Write another',
            icon: Icons.edit_outlined,
            style: GradientButtonStyle.outlined,
            onPressed: onReset,
          ),
        ],
      ),
    ).animate().fadeIn(duration: AppDurations.medium).scaleXY(begin: 0.96, curve: Curves.easeOutBack);
  }
}
