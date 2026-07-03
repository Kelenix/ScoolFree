import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_illustration.dart';
import '../../../shared/widgets/app_message_dialog.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scool_card.dart';
import '../application/premium_controller.dart';
import '../data/purchase_service.dart';

/// Plans d'abonnement proposés.
enum _Plan { monthly, annual }

/// Offres RevenueCat (vide si non configuré). Chargées une fois par ouverture.
final _offeringsProvider = FutureProvider.autoDispose<List<Package>>((ref) {
  return ref.read(purchaseServiceProvider).offerings();
});

/// Écran d'abonnement (paywall). Choix mensuel/annuel ; prix réels **localisés**
/// via RevenueCat quand il est configuré (sinon aperçu dev). L'achat réel passe
/// par RevenueCat ; la simulation n'existe qu'en build debug.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  _Plan _selected = _Plan.annual; // meilleure offre par défaut
  bool _busy = false;

  Package? _packageFor(_Plan plan, List<Package> packages) {
    final wanted =
        plan == _Plan.annual ? PackageType.annual : PackageType.monthly;
    for (final p in packages) {
      if (p.packageType == wanted) return p;
    }
    return null;
  }

  Future<void> _subscribe(List<Package> packages) async {
    final service = ref.read(purchaseServiceProvider);
    final l10n = AppLocalizations.of(context);

    if (service.isConfigured) {
      final package = _packageFor(_selected, packages);
      if (package == null) {
        await showAppMessageDialog(context, message: l10n.commonError);
        return;
      }
      setState(() => _busy = true);
      await service.purchase(package); // le listener met à jour le Premium
      if (mounted) setState(() => _busy = false);
    } else if (kDebugMode) {
      // Aperçu développeur uniquement (jamais en production).
      ref.read(premiumProvider.notifier).setActive(true);
    } else {
      await showAppMessageDialog(
        context,
        message: l10n.paywallComingSoon,
        isError: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPremium = ref.watch(premiumProvider);
    final packages = ref.watch(_offeringsProvider).value ?? const [];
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
                      price: _packageFor(_Plan.monthly, packages)
                              ?.storeProduct
                              .priceString ??
                          l10n.paywallMonthlyPrice,
                      selected: _selected == _Plan.monthly,
                      onTap: () => setState(() => _selected = _Plan.monthly),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _PlanCard(
                      title: l10n.paywallAnnual,
                      price: _packageFor(_Plan.annual, packages)
                              ?.storeProduct
                              .priceString ??
                          l10n.paywallAnnualPrice,
                      hint: l10n.paywallAnnualHint,
                      selected: _selected == _Plan.annual,
                      onTap: () => setState(() => _selected = _Plan.annual),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: l10n.paywallSubscribe,
                icon: Icons.workspace_premium_rounded,
                color: gold,
                isLoading: _busy,
                onPressed: _busy ? null : () => _subscribe(packages),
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
            // Note « aperçu simulé » uniquement en dev.
            if (kDebugMode && !ref.read(purchaseServiceProvider).isConfigured)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Text(l10n.paywallDevNote,
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall
                        ?.copyWith(color: context.scool.textMuted)),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
    this.hint,
  });

  final String title;
  final String price;
  final bool selected;
  final VoidCallback onTap;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.xpGold;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.14)
              : context.theme.cardTheme.color,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: selected ? accent : context.scool.border,
            width: selected ? 2.5 : 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? accent : context.scool.textMuted,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(title,
                      style: context.text.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(price,
                style: context.text.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            if (hint != null) ...[
              const SizedBox(height: 2),
              Text(hint!,
                  style: context.text.bodySmall
                      ?.copyWith(color: accent, fontWeight: FontWeight.w700)),
            ],
          ],
        ),
      ),
    );
  }
}
