import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_controller.dart';

/// Séparateur « ou » + bouton « Continuer avec Google », partagé par les écrans
/// de connexion et d'inscription. Masqué si `GOOGLE_WEB_CLIENT_ID` n'est pas
/// fourni au build (dev sans config Google).
class GoogleAuthSection extends ConsumerWidget {
  const GoogleAuthSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!Env.hasGoogleSignIn) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(l10n.authOrSeparator, style: context.text.bodySmall),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton.icon(
          onPressed: isLoading
              ? null
              : () =>
                  ref.read(authControllerProvider.notifier).signInWithGoogle(),
          icon: const _GoogleGlyph(),
          label: Text(l10n.authContinueWithGoogle),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          ),
        ),
      ],
    );
  }
}

/// « G » stylisé (pas d'asset logo Google embarqué).
class _GoogleGlyph extends StatelessWidget {
  const _GoogleGlyph();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Color(0xFF4285F4),
      ),
    );
  }
}
