import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';

/// Page légale (politique de confidentialité / CGU). Contenu à finaliser avant
/// publication (voir docs/manual-tasks.md).
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.kind});

  /// 'privacy' ou 'terms'.
  final String kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool privacy = kind == 'privacy';
    return Scaffold(
      appBar: AppBar(
        title: Text(privacy ? l10n.settingsPrivacy : l10n.settingsTerms),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Text(
            privacy ? l10n.legalPrivacyBody : l10n.legalTermsBody,
            style: context.text.bodyLarge?.copyWith(height: 1.6),
          ),
        ),
      ),
    );
  }
}
