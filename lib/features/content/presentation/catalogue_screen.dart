import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_message_dialog.dart';
import '../../../shared/widgets/scool_card.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../offline/data/offline_pack_service.dart';
import '../../premium/application/premium_controller.dart';
import '../application/content_providers.dart';
import '../domain/professions_catalog.dart';

/// Catalogue des métiers disponibles : choisir/changer le parcours actif
/// (Phase 4) et télécharger les packs hors-ligne (Phase 6, Premium).
class CatalogueScreen extends ConsumerStatefulWidget {
  const CatalogueScreen({super.key});

  @override
  ConsumerState<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends ConsumerState<CatalogueScreen> {
  final Set<String> _downloading = {};

  Future<void> _toggleDownload(String slug) async {
    final l10n = AppLocalizations.of(context);
    // Téléchargement hors-ligne = fonctionnalité Premium (INTAKE 6.2).
    if (!ref.read(premiumProvider)) {
      await showAppMessageDialog(context,
          message: l10n.offlinePremium, isError: false);
      if (mounted) context.pushNamed('premium');
      return;
    }
    final packs = ref.read(downloadedPacksProvider.notifier);
    if (ref.read(downloadedPacksProvider).contains(slug)) {
      await packs.remove(slug);
      return;
    }
    setState(() => _downloading.add(slug));
    try {
      await packs.download(slug);
      final size = await ref.read(offlinePackServiceProvider).sizeOf(slug);
      if (mounted && size != null) {
        await showAppMessageDialog(context,
            message: l10n.offlineDone(
                '${(size / (1024 * 1024)).toStringAsFixed(1)} Mo'),
            isError: false);
      }
    } catch (_) {
      if (mounted) {
        await showAppMessageDialog(context, message: l10n.commonError);
      }
    } finally {
      if (mounted) setState(() => _downloading.remove(slug));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final professionsAsync = ref.watch(professionsProvider);
    final active = ref.watch(activeProfessionProvider);
    final downloaded = ref.watch(downloadedPacksProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.catalogueTitle)),
      body: SafeArea(
        child: professionsAsync.when(
          loading: () => const SkeletonCards(count: 5, cardHeight: 92),
          error: (e, _) => Center(child: Text(l10n.commonError)),
          data: (professions) => ListView(
            padding: AppSpacing.screenPadding,
            children: [
              Text(l10n.catalogueSubtitle,
                  style: context.text.bodyLarge
                      ?.copyWith(color: context.scool.textMuted)),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.offlineWifiHint,
                  style: context.text.bodySmall
                      ?.copyWith(color: context.scool.textMuted)),
              const SizedBox(height: AppSpacing.lg),
              for (final p in professions) ...[
                _ProfessionCard(
                  name: p.name,
                  icon: professionIcon(p.slug),
                  accent: professionColor(p.slug),
                  active: p.slug == active,
                  downloaded: downloaded.contains(p.slug),
                  downloading: _downloading.contains(p.slug),
                  onDownload: () => _toggleDownload(p.slug),
                  onTap: () {
                    ref
                        .read(activeProfessionProvider.notifier)
                        .setActive(p.slug);
                    context.pop();
                  },
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfessionCard extends StatelessWidget {
  const _ProfessionCard({
    required this.name,
    required this.icon,
    required this.accent,
    required this.active,
    required this.downloaded,
    required this.downloading,
    required this.onDownload,
    required this.onTap,
  });

  final String name;
  final IconData icon;

  /// Couleur d'accent propre au métier (icône, surbrillance).
  final Color accent;
  final bool active;
  final bool downloaded;
  final bool downloading;
  final VoidCallback onDownload;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = accent;
    return ScoolCard(
      onTap: onTap,
      background: active ? color.withValues(alpha: 0.10) : null,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: AppRadius.card,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.text.titleLarge, maxLines: 2),
                if (downloaded)
                  Row(
                    children: [
                      Icon(Icons.offline_pin_rounded,
                          size: 14, color: context.scool.success),
                      const SizedBox(width: 4),
                      Text(l10n.offlineDownloaded,
                          style: context.text.bodySmall
                              ?.copyWith(color: context.scool.success)),
                    ],
                  ),
              ],
            ),
          ),
          // Téléchargement hors-ligne (Premium).
          if (downloading)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.sm),
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            )
          else
            IconButton(
              tooltip:
                  downloaded ? l10n.offlineDelete : l10n.offlineDownload,
              icon: Icon(
                downloaded
                    ? Icons.delete_outline_rounded
                    : Icons.download_for_offline_outlined,
                color: downloaded
                    ? context.scool.danger
                    : context.scool.textMuted,
              ),
              onPressed: onDownload,
            ),
          if (active)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(l10n.catalogueActive,
                  style: context.text.labelLarge?.copyWith(color: color)),
            ),
        ],
      ),
    );
  }
}
