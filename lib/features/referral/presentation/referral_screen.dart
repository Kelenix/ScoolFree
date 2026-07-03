import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/scool_card.dart';
import '../application/referral_controller.dart';

/// Écran de parrainage : ton code (partage/copie), saisie d'un code ami
/// (→ 3 jours Premium), compteur de parrainages.
class ReferralScreen extends ConsumerStatefulWidget {
  const ReferralScreen({super.key});

  @override
  ConsumerState<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends ConsumerState<ReferralScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _redeem(AppLocalizations l10n) {
    final result = ref.read(referralControllerProvider.notifier).redeem(_input.text);
    final message = switch (result) {
      RedeemResult.success => l10n.referralSuccess,
      RedeemResult.ownCode => l10n.referralErrorOwn,
      RedeemResult.alreadyRedeemed => l10n.referralErrorRedeemed,
      RedeemResult.empty => l10n.referralErrorEmpty,
    };
    if (result == RedeemResult.success) _input.clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final info = ref.watch(referralControllerProvider);
    const gold = AppColors.xpGold;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.referralTitle)),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            const SizedBox(height: AppSpacing.md),
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.card_giftcard_rounded,
                    size: 52, color: gold),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.referralReward,
                textAlign: TextAlign.center, style: context.text.titleLarge),
            const SizedBox(height: AppSpacing.xl),

            // Ton code
            Text(l10n.referralYourCode,
                style: context.text.bodySmall
                    ?.copyWith(color: context.scool.textMuted)),
            const SizedBox(height: AppSpacing.sm),
            ScoolCard(
              onTap: () {
                Clipboard.setData(ClipboardData(text: info.code));
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                      SnackBar(content: Text(l10n.referralCopied)));
              },
              child: Row(
                children: [
                  Expanded(
                    child: Text(info.code,
                        style: context.text.headlineMedium?.copyWith(
                            letterSpacing: 4, fontWeight: FontWeight.w900)),
                  ),
                  const Icon(Icons.copy_rounded),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: l10n.referralShare,
              icon: Icons.share_rounded,
              onPressed: () => SharePlus.instance.share(
                ShareParams(text: l10n.referralShareMessage(info.code)),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.referralCount(info.referrals),
                style: context.text.bodySmall
                    ?.copyWith(color: context.scool.textMuted)),

            const Divider(height: AppSpacing.xxl),

            // Saisir un code
            Text(l10n.referralEnterTitle, style: context.text.titleLarge),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _input,
              textCapitalization: TextCapitalization.characters,
              enabled: !info.redeemed,
              decoration: InputDecoration(hintText: l10n.referralEnterHint),
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: l10n.referralRedeem,
              onPressed: info.redeemed ? null : () => _redeem(l10n),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(l10n.referralServerNote,
                textAlign: TextAlign.center,
                style: context.text.bodySmall
                    ?.copyWith(color: context.scool.textMuted)),
          ],
        ),
      ),
    );
  }
}
