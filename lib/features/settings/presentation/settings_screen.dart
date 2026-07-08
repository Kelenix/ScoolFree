import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/local/onboarding_store.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_x.dart';
import '../../../features/content/presentation/parcours_screen.dart' show levelLabel;
import '../../../features/hearts/application/hearts_controller.dart';
import '../../../features/notifications/notification_service.dart';
import '../../../features/onboarding/data/profile_repository.dart';
import '../../../features/premium/application/premium_controller.dart';
import '../../../features/progress/application/progress_controller.dart';
import '../../../features/review/application/spaced_repetition_controller.dart';
import '../../../features/social/application/public_profile_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/scool_card.dart';
import '../application/settings_controller.dart';

/// Paramètres : compte, apprentissage, notifications, langue, légal, et
/// suppression de compte (RGPD).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final store = ref.watch(onboardingStoreProvider);
    final progress = ref.watch(progressControllerProvider);
    final visibility = ref.watch(visibilityControllerProvider);

    final email = _sessionEmail();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            _Section(title: l10n.settingsSectionAccount, children: [
              _Tile(
                icon: Icons.badge_rounded,
                label: l10n.settingsName,
                value: progress.displayName,
                onTap: () => _editName(context, ref, progress.displayName),
              ),
              _Tile(
                icon: Icons.email_rounded,
                label: l10n.settingsEmail,
                value: email ?? l10n.settingsNotConnected,
              ),
            ]),
            _Section(title: l10n.settingsPremium, children: [
              _Tile(
                icon: Icons.workspace_premium_rounded,
                label: l10n.settingsPremium,
                value: ref.watch(premiumProvider)
                    ? l10n.settingsPremiumActive
                    : l10n.settingsPremiumInactive,
                onTap: () => context.pushNamed('premium'),
              ),
              _Tile(
                icon: Icons.card_giftcard_rounded,
                label: l10n.settingsReferral,
                onTap: () => context.pushNamed('referral'),
              ),
              // Simulation Premium : outil de dev uniquement, absent en production.
              if (kDebugMode)
                SwitchListTile(
                  secondary: const Icon(Icons.science_rounded),
                  title: Text(l10n.settingsSimulatePremium),
                  value: ref.watch(premiumProvider),
                  onChanged: (v) =>
                      ref.read(premiumProvider.notifier).setActive(v),
                ),
            ]),
            _Section(title: l10n.settingsSectionPublicProfile, children: [
              SwitchListTile(
                secondary: const Icon(Icons.public_rounded),
                title: Text(l10n.settingsPublicProfileToggle),
                subtitle: Text(l10n.settingsPublicProfileHint),
                value: visibility.isPublic,
                onChanged: (v) =>
                    ref.read(visibilityControllerProvider.notifier).setPublic(v),
              ),
              _VisibilityToggle(
                label: l10n.settingsPublicShowParcours,
                value: visibility.showParcours,
                enabled: visibility.isPublic,
                onChanged: (v) => ref
                    .read(visibilityControllerProvider.notifier)
                    .setShowParcours(v),
              ),
              _VisibilityToggle(
                label: l10n.settingsPublicShowBadges,
                value: visibility.showBadges,
                enabled: visibility.isPublic,
                onChanged: (v) => ref
                    .read(visibilityControllerProvider.notifier)
                    .setShowBadges(v),
              ),
              _VisibilityToggle(
                label: l10n.settingsPublicShowRank,
                value: visibility.showRank,
                enabled: visibility.isPublic,
                onChanged: (v) => ref
                    .read(visibilityControllerProvider.notifier)
                    .setShowRank(v),
              ),
              _VisibilityToggle(
                label: l10n.settingsPublicShowStats,
                value: visibility.showStats,
                enabled: visibility.isPublic,
                onChanged: (v) => ref
                    .read(visibilityControllerProvider.notifier)
                    .setShowStats(v),
              ),
              if (visibility.code.isNotEmpty) ...[
                _Tile(
                  icon: Icons.tag_rounded,
                  label: l10n.settingsPublicCode,
                  value: visibility.code,
                  enabled: visibility.isPublic,
                  onTap: () => _sharePublicProfile(context, visibility.code),
                ),
                _Tile(
                  icon: Icons.visibility_rounded,
                  label: l10n.settingsPublicView,
                  enabled: visibility.isPublic,
                  onTap: () => context.pushNamed('publicProfile',
                      pathParameters: {'code': visibility.code}),
                ),
              ],
              _Tile(
                icon: Icons.person_search_rounded,
                label: l10n.settingsPublicOpen,
                onTap: () => _openProfileByCode(context),
              ),
            ]),
            _Section(title: l10n.settingsSectionLearning, children: [
              _Tile(
                icon: Icons.flag_rounded,
                label: l10n.settingsDailyGoal,
                value: l10n.settingsGoalMinutes(store.dailyGoalMinutes),
                onTap: () => _pickGoal(context, ref, store.dailyGoalMinutes),
              ),
              _Tile(
                icon: Icons.stairs_rounded,
                label: l10n.settingsLevel,
                value: levelLabel(
                    l10n, store.startingLevelCode ?? 'debutant'),
                onTap: () => _pickLevel(
                    context, ref, store.startingLevelCode ?? 'debutant'),
              ),
            ]),
            _Section(title: l10n.settingsSectionNotifications, children: [
              SwitchListTile(
                secondary: const Icon(Icons.notifications_rounded),
                title: Text(l10n.settingsDailyReminder),
                value: settings.remindersEnabled,
                onChanged: (v) {
                  ref
                      .read(settingsControllerProvider.notifier)
                      .setRemindersEnabled(v);
                  _syncReminder(context, ref);
                },
              ),
              _Tile(
                icon: Icons.schedule_rounded,
                label: l10n.settingsReminderTime,
                value: settings.reminderTime.format(context),
                enabled: settings.remindersEnabled,
                onTap: () async {
                  final t = await showTimePicker(
                      context: context, initialTime: settings.reminderTime);
                  if (t != null && context.mounted) {
                    ref
                        .read(settingsControllerProvider.notifier)
                        .setReminderTime(t);
                    _syncReminder(context, ref);
                  }
                },
              ),
            ]),
            _Section(title: l10n.settingsSectionLanguage, children: [
              _Tile(
                icon: Icons.language_rounded,
                label: l10n.settingsLanguage,
                value: _langLabel(l10n, settings.languageCode),
                onTap: () => _pickLanguage(context, ref, settings.languageCode),
              ),
            ]),
            _Section(title: l10n.settingsSectionLegal, children: [
              _Tile(
                icon: Icons.privacy_tip_rounded,
                label: l10n.settingsPrivacy,
                onTap: () => context.pushNamed('legal',
                    pathParameters: {'kind': 'privacy'}),
              ),
              _Tile(
                icon: Icons.description_rounded,
                label: l10n.settingsTerms,
                onTap: () => context
                    .pushNamed('legal', pathParameters: {'kind': 'terms'}),
              ),
            ]),
            const SizedBox(height: AppSpacing.md),
            _DeleteButton(onTap: () => _deleteAccount(context, ref)),
          ],
        ),
      ),
    );
  }

  /// Planifie ou annule le rappel quotidien selon les réglages courants.
  void _syncReminder(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.read(settingsControllerProvider);
    final svc = ref.read(notificationServiceProvider);
    if (s.remindersEnabled) {
      svc.scheduleDailyReminder(
        hour: s.reminderHour,
        minute: s.reminderMinute,
        title: l10n.notifReminderTitle,
        body: l10n.notifReminderBody,
      );
    } else {
      svc.cancelDailyReminder();
    }
  }

  /// Partage le code de profil public (message texte natif : WhatsApp, etc.).
  Future<void> _sharePublicProfile(BuildContext context, String code) async {
    final l10n = AppLocalizations.of(context);
    await SharePlus.instance
        .share(ShareParams(text: l10n.publicProfileShareMessage(code)));
  }

  /// Saisie d'un code pour ouvrir le profil public d'un autre utilisateur.
  Future<void> _openProfileByCode(BuildContext context) async {
    final controller = TextEditingController();
    final l10n = AppLocalizations.of(context);
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsPublicOpen),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(hintText: l10n.settingsPublicOpenHint),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonCancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: Text(l10n.commonOpen)),
        ],
      ),
    );
    if (code != null && code.isNotEmpty && context.mounted) {
      context.pushNamed('publicProfile',
          pathParameters: {'code': code.toUpperCase()});
    }
  }

  String? _sessionEmail() {
    if (!Env.hasSupabaseConfig) return null;
    try {
      return Supabase.instance.client.auth.currentUser?.email;
    } catch (_) {
      return null;
    }
  }

  String _langLabel(AppLocalizations l10n, String? code) {
    switch (code) {
      case 'fr':
        return l10n.settingsLangFr;
      case 'en':
        return l10n.settingsLangEn;
      default:
        return l10n.settingsLangSystem;
    }
  }

  Future<void> _editName(
      BuildContext context, WidgetRef ref, String current) async {
    final controller = TextEditingController(text: current);
    final l10n = AppLocalizations.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsEditName),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l10n.commonCancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: Text(l10n.commonSave)),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty) {
      ref.read(progressControllerProvider.notifier).setDisplayName(name);
      // Propagé au compte : sinon le nom du compte (relu à chaque connexion)
      // écraserait la modification à la prochaine session.
      unawaited(ref.read(profileRepositoryProvider).updateDisplayName(name));
    }
  }

  Future<void> _pickGoal(
      BuildContext context, WidgetRef ref, int current) async {
    final l10n = AppLocalizations.of(context);
    final choice = await _choose<int>(context, l10n.settingsDailyGoal, [
      for (final m in const [5, 10, 15])
        (m, l10n.settingsGoalMinutes(m), m == current),
    ]);
    if (choice != null) {
      await ref.read(onboardingStoreProvider).setDailyGoal(choice);
      ref.invalidate(progressControllerProvider);
    }
  }

  Future<void> _pickLevel(
      BuildContext context, WidgetRef ref, String current) async {
    final l10n = AppLocalizations.of(context);
    final choice = await _choose<String>(context, l10n.settingsLevel, [
      for (final code in const ['debutant', 'intermediaire', 'avance'])
        (code, levelLabel(l10n, code), code == current),
    ]);
    if (choice != null) {
      await ref.read(onboardingStoreProvider).setStartingLevel(choice);
    }
  }

  Future<void> _pickLanguage(
      BuildContext context, WidgetRef ref, String? current) async {
    final l10n = AppLocalizations.of(context);
    // 'system' représente l'absence de forçage (langue du système).
    final choice = await _choose<String>(context, l10n.settingsLanguage, [
      ('system', l10n.settingsLangSystem, current == null),
      ('fr', l10n.settingsLangFr, current == 'fr'),
      ('en', l10n.settingsLangEn, current == 'en'),
    ]);
    if (choice == null) return; // annulé
    ref
        .read(settingsControllerProvider.notifier)
        .setLanguage(choice == 'system' ? null : choice);
  }

  Future<T?> _choose<T>(BuildContext context, String title,
      List<(T, String, bool)> options) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title),
        children: [
          for (final (value, label, selected) in options)
            ListTile(
              title: Text(label),
              trailing: selected
                  ? Icon(Icons.check_rounded, color: ctx.colors.primary)
                  : null,
              onTap: () => Navigator.pop(ctx, value),
            ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsDeleteConfirmTitle),
        content: Text(l10n.settingsDeleteConfirmBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonDelete,
                style: TextStyle(color: context.scool.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    // Suppression serveur (si session) via Edge Function, best-effort.
    if (Env.hasSupabaseConfig) {
      try {
        final client = Supabase.instance.client;
        if (client.auth.currentUser != null) {
          await client.functions.invoke('delete-account');
        }
        await client.auth.signOut();
      } catch (_) {
        // On efface quand même les données locales ci-dessous.
      }
    }

    // Effacement complet des données locales.
    await ref.read(sharedPreferencesProvider).clear();
    ref.invalidate(progressControllerProvider);
    ref.invalidate(heartsControllerProvider);
    ref.invalidate(spacedRepetitionControllerProvider);
    ref.invalidate(settingsControllerProvider);

    if (context.mounted) context.go('/onboarding');
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xs, AppSpacing.lg, 0, AppSpacing.sm),
          child: Text(title.toUpperCase(),
              style: context.text.labelLarge
                  ?.copyWith(color: context.scool.textMuted)),
        ),
        ScoolCard(
          padding: EdgeInsets.zero,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: value == null
            ? (onTap != null ? const Icon(Icons.chevron_right) : null)
            : Text(value!,
                style: context.text.bodyMedium
                    ?.copyWith(color: context.scool.textMuted)),
        onTap: enabled ? onTap : null,
      ),
    );
  }
}

/// Sous-bascule de visibilité, grisée/inactive tant que le profil public
/// maître n'est pas activé.
class _VisibilityToggle extends StatelessWidget {
  const _VisibilityToggle({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: SwitchListTile(
        contentPadding:
            const EdgeInsets.only(left: AppSpacing.xl, right: AppSpacing.md),
        title: Text(label),
        value: value,
        onChanged: enabled ? onChanged : null,
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(Icons.delete_forever_rounded, color: context.scool.danger),
      label: Text(l10n.settingsDeleteAccount,
          style: TextStyle(color: context.scool.danger)),
    );
  }
}
