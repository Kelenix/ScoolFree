import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/primary_button.dart';
import '../domain/content_models.dart';

/// Bulle de démarrage d'un module (au tap d'un nœud du parcours), façon Duolingo :
/// titre du module + « Commencer » → micro-leçon puis quiz.
void showModuleStartSheet(BuildContext context, ModuleInfo module) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _ModuleStartSheet(module: module),
  );
}

class _ModuleStartSheet extends StatelessWidget {
  const _ModuleStartSheet({required this.module});
  final ModuleInfo module;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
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
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              decoration: BoxDecoration(
                color: context.scool.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Text(module.title, style: context.text.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(Icons.menu_book_rounded,
                  size: 18, color: context.scool.textMuted),
              const SizedBox(width: AppSpacing.xs),
              Text(l10n.moduleStartSubtitle,
                  style: context.text.bodyMedium
                      ?.copyWith(color: context.scool.textMuted)),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: l10n.parcoursStart,
            icon: Icons.play_arrow_rounded,
            onPressed: () {
              Navigator.of(context).pop();
              context.pushNamed('module',
                  pathParameters: {'id': module.id}, extra: module);
            },
          ),
        ],
      ),
    );
  }
}
