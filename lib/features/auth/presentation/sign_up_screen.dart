import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_message_dialog.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scool_text_field.dart';
import '../application/auth_controller.dart';
import '../application/auth_error.dart';
import '../data/auth_repository.dart';
import 'auth_header.dart';
import 'auth_validators.dart';
import 'google_auth_section.dart';

/// Écran d'inscription par email + mot de passe (+ prénom).
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref.read(authControllerProvider.notifier).signUp(
          email: _email.text,
          password: _password.text,
          displayName: _name.text,
        );
    if (!mounted) return;
    // Inscription acceptée mais sans session → Supabase exige la confirmation
    // de l'email (réglage serveur). Sans ce message, « rien ne se passe ».
    final succeeded = ref.read(authControllerProvider) is AsyncData;
    if (succeeded &&
        ref.read(authRepositoryProvider).currentSession == null) {
      showAppMessageDialog(
        context,
        message: AppLocalizations.of(context).authConfirmEmailPrompt,
        isError: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final v = AuthValidators(l10n);
    final state = ref.watch(authControllerProvider);

    ref.listen(authControllerProvider, (prev, next) {
      if (next is AsyncError) {
        showAppMessageDialog(context, message: authErrorMessage(next.error));
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.authSignUpTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  const AuthHeader(),
                  const SizedBox(height: AppSpacing.xl),
                  ScoolTextField(
                    label: l10n.authNameLabel,
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.givenName],
                    validator: v.name,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ScoolTextField(
                    label: l10n.authEmailLabel,
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: v.email,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ScoolTextField(
                    label: l10n.authPasswordLabel,
                    controller: _password,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: v.password,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryButton(
                    label: l10n.authSignUpCta,
                    isLoading: state.isLoading,
                    onPressed: state.isLoading ? null : _submit,
                  ),
                  const GoogleAuthSection(),
                  const SizedBox(height: AppSpacing.lg),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(l10n.authHaveAccount),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
