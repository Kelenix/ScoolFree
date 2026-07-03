import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_illustration.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scool_card.dart';
import '../application/premium_controller.dart';
import '../data/purchase_service.dart';

/// Écran d'abonnement (paywall). En dev, « S'abonner » active un Premium simulé ;
/// l'achat réel passera par RevenueCat (Inc-18).
class PaywallScreen extends ConsumerWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isPremium = ref.watch(premiumProvider);
    const gold = AppColors.xpGold;

    final benefits = [
      (Icons.favorite_rounded, l10n.paywallBenefitHearts),
      (Icons.block_rounded, l10n.paywallBenefitNoAds),
      (Icons.lock_open_rounded, l10n.paywallBenefitLevels),
      (Icons.menu_book_rounded, l10n.paywallBenefitExplanations),
      (Icons.cloud_download_rounded, l10n.paywallBenefitOffline),
      (Icons.insights_rounded, l10n.paywallBenefitStats),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.premiumBadge)),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            const SizedBox(height: AppSpacing.md),
            const AppIllustration('premium', height: 150),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.paywallTitle,
                textAlign: TextAlign.center, style: context.text.headlineMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.paywallSubtitle,
                textAlign: TextAlign.center,
                style: context.text.bodyLarge
                    ?.copyWith(color: context.scool.textMuted)),
            const SizedBox(height: AppSpacing.xl),
            ScoolCard(
              child: Column(
                children: [
                  for (final (icon, label) in benefits) ...[
                    Row(
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: context.scool.success, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Icon(icon, color: gold, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                            child: Text(label, style: context.text.bodyLarge)),
                      ],
                    ),
                    if (label != benefits.last.$2)
                      const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (isPremium)
              ScoolCard(
                background: gold.withValues(alpha: 0.12),
                child: Row(
                  children: [
                    const Icon(Icons.verified_rounded, color: gold),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                        child: Text(l10n.paywallActive,
                            style: context.text.titleMedium)),
                  ],
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: _PlanCard(
                      title: l10n.paywallMonthly,
                      price: l10n.paywallMonthlyPrice,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _PlanCard(
                      title: l10n.paywallAnnual,
                      price: l10n.paywallAnnualPrice,
                      hint: l10n.paywallAnnualHint,
                      highlighted: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: l10n.paywallSubscribe,
                icon: Icons.workspace_premium_rounded,
                color: gold,
                onPressed: () => _subscribe(ref),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (isPremium)
              Center(
                child: TextButton(
                  onPressed: () =>
                      ref.read(premiumProvider.notifier).setActive(false),
                  child: Text(l10n.paywallManage),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.paywallDevNote,
                textAlign: TextAlign.center,
                style: context.text.bodySmall
                    ?.copyWith(color: context.scool.textMuted)),
          ],
        ),
      ),
    );
  }
}

/// Achat : RevenueCat si configuré (achat réel), sinon abonnement simulé (dev).
Future<void> _subscribe(WidgetRef ref) async {
  final service = ref.read(purchaseServiceProvider);
  if (service.isConfigured) {
    final packages = await service.offerings();
    if (packages.isNotEmpty) {
      await service.purchase(packages.first); // le listener met à jour le Premium
    }
  } else {
    ref.read(premiumProvider.notifier).setActive(true);
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    this.hint,
    this.highlighted = false,
  });

  final String title;
  final String price;
  final String? hint;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? AppColors.xpGold : context.scool.border;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.xpGold.withValues(alpha: 0.10)
            : context.theme.cardTheme.color,
        borderRadius: AppRadius.card,
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: context.text.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.xs),
          Text(price, style: context.text.bodyMedium),
          if (hint != null) ...[
            const SizedBox(height: 2),
            Text(hint!,
                style: context.text.bodySmall
                    ?.copyWith(color: AppColors.xpGold, fontWeight: FontWeight.w700)),
          ],
        ],
      ),
    );
  }
}
