import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/glossary_models.dart';

/// Affiche la définition d'un terme dans une feuille glissant du bas.
void showGlossaryTermSheet(BuildContext context, GlossaryTerm term) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => GlossaryTermSheet(term: term),
  );
}

class GlossaryTermSheet extends StatelessWidget {
  const GlossaryTermSheet({super.key, required this.term});
  final GlossaryTerm term;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg,
          AppSpacing.lg + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: BoxDecoration(
                color: context.scool.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Row(
            children: [
              Icon(Icons.menu_book_rounded, color: context.colors.secondary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(term.term, style: context.text.headlineMedium),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(term.shortDefinition,
              style: context.text.bodyLarge?.copyWith(height: 1.5)),
          if (term.concreteExample != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: context.colors.secondary.withValues(alpha: 0.10),
                borderRadius: AppRadius.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.glossaryExample.toUpperCase(),
                      style: context.text.labelLarge
                          ?.copyWith(color: context.colors.secondary)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(term.concreteExample!,
                      style: context.text.bodyMedium?.copyWith(height: 1.5)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
