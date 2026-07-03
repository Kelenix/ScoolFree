import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_message_dialog.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scool_text_field.dart';
import '../application/auth_controller.dart';
import '../application/auth_error.dart';
import 'auth_header.dart';
import 'auth_validators.dart';
import 'google_auth_section.dart';

/// Écran de connexion par email + mot de passe.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(authControllerProvider.notifier)
        .signIn(email: _email.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final v = AuthValidators(l10n);
    final state = ref.watch(authControllerProvider);

    // Affiche les erreurs d'authentification (la navigation en cas de succès
    // est gérée par le redirect du routeur sur changement de session).
    ref.listen(authControllerProvider, (prev, next) {
      if (next is AsyncError) {
        showAppMessageDialog(context, message: authErrorMessage(next.error));
      }
    });

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.md),
                  const AuthHeader(),
                  const SizedBox(height: AppSpacing.xl),
                  Text(l10n.authSignInTitle,
                      textAlign: TextAlign.center,
                      style: context.text.headlineMedium),
                  const SizedBox(height: AppSpacing.xl),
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
                    autofillHints: const [AutofillHints.password],
                    validator: v.password,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => context.pushNamed('forgotPassword'),
                      child: Text(l10n.authForgotPassword),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: l10n.authSignInCta,
                    isLoading: state.isLoading,
                    onPressed: state.isLoading ? null : _submit,
                  ),
                  const GoogleAuthSection(),
                  const SizedBox(height: AppSpacing.lg),
                  TextButton(
                    onPressed: () => context.pushNamed('signUp'),
                    child: Text(l10n.authNoAccount),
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
