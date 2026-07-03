import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_message_dialog.dart';
import '../../../shared/widgets/mascot.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../ads/ad_service.dart';
import '../application/hearts_controller.dart';

/// Écran « plus de vies » : compte à rebours vers la prochaine recharge, option
/// pub récompensée (Phase 3), retour. Se met à jour chaque seconde et rafraîchit
/// les vies (la recharge débloque automatiquement la reprise).
class OutOfHeartsView extends ConsumerStatefulWidget {
  const OutOfHeartsView({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  ConsumerState<OutOfHeartsView> createState() => _OutOfHeartsViewState();
}

class _OutOfHeartsViewState extends ConsumerState<OutOfHeartsView> {
  Timer? _timer;
  bool _loadingAd = false;

  Future<void> _watchAd() async {
    setState(() => _loadingAd = true);
    final earned = await ref.read(adServiceProvider).showRewarded();
    if (!mounted) return;
    setState(() => _loadingAd = false);
    if (earned) {
      // Vies rechargées : le quiz écoute les cœurs et réaffiche AUTOMATIQUEMENT
      // la question en cours — surtout ne pas quitter l'écran.
      ref.read(heartsControllerProvider.notifier).refill();
    } else {
      showAppMessageDialog(context,
          message: AppLocalizations.of(context).commonError);
    }
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      // Applique la régénération temporelle (peut redonner une vie).
      ref.read(heartsControllerProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format(Duration d) {
    if (d.isNegative) return '0 s';
    if (d.inHours > 0) return '${d.inHours} h ${d.inMinutes.remainder(60)} min';
    if (d.inMinutes > 0) {
      return '${d.inMinutes} min ${d.inSeconds.remainder(60)} s';
    }
    return '${d.inSeconds} s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(heartsControllerProvider);
    final next = state.nextRefillAt;
    final remaining = next?.difference(DateTime.now());

    return SafeArea(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          children: [
            const Spacer(),
            const Mascot(MascotPose.sad, height: 140),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.heartsOutTitle, style: context.text.headlineMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.heartsOutBody,
                textAlign: TextAlign.center,
                style: context.text.bodyLarge
                    ?.copyWith(color: context.scool.textMuted)),
            if (remaining != null) ...[
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.scool.heart.withValues(alpha: 0.12),
                  borderRadius: AppRadius.card,
                ),
                child: Text(
                  l10n.heartsNextRefillIn(_format(remaining)),
                  style: context.text.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ],
            const Spacer(),
            // Pub récompensée : recharge les vies et reprend le quiz sur place.
            PrimaryButton(
              label: l10n.heartsWatchAd,
              icon: Icons.ondemand_video_rounded,
              isLoading: _loadingAd,
              onPressed: _loadingAd ? null : _watchAd,
            ),
            const SizedBox(height: AppSpacing.md),
            // Vies infinies → abonnement Premium (INTAKE 1.5 / 3.1).
            PrimaryButton(
              label: l10n.heartsGoUnlimited,
              icon: Icons.workspace_premium_rounded,
              color: context.scool.xpGold,
              onPressed: () => context.pushNamed('premium'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
                onPressed: widget.onBack, child: Text(l10n.commonQuit)),
          ],
        ),
      ),
    );
  }
}
