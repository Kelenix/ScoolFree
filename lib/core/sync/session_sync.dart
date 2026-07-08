import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/onboarding/data/profile_repository.dart';
import '../../features/premium/application/premium_controller.dart';
import '../../features/progress/application/progress_controller.dart';
import '../../features/progress/data/progress_repository.dart';
import '../../features/progress/data/progress_service.dart';
import '../../features/social/application/public_profile_controller.dart';
import '../../routing/app_router.dart';
import '../local/onboarding_store.dart';

/// Réconcilie l'état **local** (onboarding, progression, premium) avec le
/// serveur **à chaque connexion**.
///
/// Nécessaire car l'onboarding se fait avant la création du compte : sans cette
/// synchro, les choix d'onboarding et toute la progression ne remontent jamais
/// en base, et une reconnexion / réinstallation repart de zéro.
///
/// Règles :
/// - Onboarding : le local prime s'il est terminé (on pousse) ; sinon on hydrate
///   depuis le serveur (restauration après réinstallation).
/// - Progression : « le plus haut XP gagne » (fusion non destructive).
/// - Premium : `local || serveur`.
class SessionSyncService {
  SessionSyncService(this._ref);

  final Ref _ref;

  /// Identifiant du compte « propriétaire » du cache local. Permet de détecter
  /// un changement de compte et de purger le cache pour ne JAMAIS faire fuiter
  /// les données d'un compte vers un autre (ex. réinstallation + nouveau compte).
  static const _kOwnerUserId = 'local.ownerUserId';

  /// Empêche de resynchroniser plusieurs fois pour la même session (les
  /// rafraîchissements de token émettent aussi des évènements d'auth).
  String? _syncedUserId;

  /// À appeler sur chaque évènement d'auth. No-op hors session ou compte
  /// anonyme. Ne lève jamais (best-effort, chaque repo avale ses erreurs).
  Future<void> syncOnLogin(User? user) async {
    if (user == null || user.isAnonymous) {
      _syncedUserId = null;
      return;
    }
    if (_syncedUserId == user.id) return;
    _syncedUserId = user.id;

    try {
      await _run(user);
    } catch (e) {
      debugPrint('ScoolFree: synchro de session ignorée ($e).');
    }
  }

  Future<void> _run(User user) async {
    final prefs = _ref.read(sharedPreferencesProvider);

    // 0) Isolation par compte : si le cache local appartient à un AUTRE compte
    //    (changement de compte, ou données restaurées d'une ancienne install),
    //    on le purge intégralement. La base est la source de vérité : tout est
    //    rechargé depuis le serveur ci-dessous.
    final owner = prefs.getString(_kOwnerUserId);
    if (owner != null && owner != user.id) {
      await prefs.clear();
      _invalidateLocalState();
    }
    await prefs.setString(_kOwnerUserId, user.id);

    final profileRepo = _ref.read(profileRepositoryProvider);
    final progressRepo = _ref.read(progressRepositoryProvider);
    final onboarding = _ref.read(onboardingStoreProvider);
    final progress = _ref.read(progressServiceProvider);

    final remote = await profileRepo.fetchProfile();

    // 1) Réglages de profil public (opt-in + visibilité) : serveur fait autorité.
    if (remote != null) {
      await _ref
          .read(visibilityControllerProvider.notifier)
          .hydrateFromRemote(remote);
    }

    // 2) Onboarding — le SERVEUR est prioritaire s'il possède les données de ce
    //    compte (restauration). Sinon, si CE compte a un onboarding local (1re
    //    inscription juste après l'onboarding), on le pousse en base.
    var hydratedOnboarding = false;
    if (remote != null &&
        remote.onboardingCompleted &&
        remote.startingLevelCode != null &&
        remote.recommendedProfessionSlug != null) {
      if (!onboarding.isCompleted) {
        await onboarding.saveCompletion(
          dailyGoalMinutes: remote.dailyGoalMinutes,
          startingLevelCode: remote.startingLevelCode!,
          recommendedProfessionSlug: remote.recommendedProfessionSlug!,
        );
        hydratedOnboarding = true;
      }
    } else if (onboarding.isCompleted) {
      await profileRepo.saveOnboarding(
        dailyGoalMinutes: onboarding.dailyGoalMinutes,
        startingLevelCode: onboarding.startingLevelCode ?? 'debutant',
        recommendedProfessionSlug: onboarding.recommendedProfessionSlug ?? '',
      );
    }

    // 3) Progression : le plus haut XP gagne (après purge éventuelle, le local
    //    d'un autre compte est à zéro → le serveur restaure ce compte).
    final serverSnap = await progressRepo.fetch();
    final serverXp = (serverSnap?['total_xp'] as num?)?.toInt() ?? 0;
    if (serverSnap != null && serverXp > progress.totalXp) {
      await progress.importSnapshot(serverSnap);
      _ref.read(progressControllerProvider.notifier).refresh();
    } else {
      await progressRepo.push(progress.exportSnapshot());
    }

    // 4) Premium : local || serveur.
    final localPremium = _ref.read(premiumProvider);
    final remotePremium = remote?.isPremium ?? false;
    if (localPremium && !remotePremium) {
      await profileRepo.setPremium(true);
    } else if (remotePremium && !localPremium) {
      _ref.read(premiumProvider.notifier).applyRemote(true);
    }

    // 5) Réévalue les redirections du routeur (onboarding restauré / purgé).
    if (hydratedOnboarding) {
      _ref.read(appRouterProvider).refresh();
    }
  }

  /// Recharge les contrôleurs qui mettent le stockage local en cache, après une
  /// purge du cache (changement de compte).
  void _invalidateLocalState() {
    _ref.invalidate(progressControllerProvider);
    _ref.invalidate(premiumProvider);
    _ref.invalidate(visibilityControllerProvider);
    _ref.read(appRouterProvider).refresh();
  }
}

final sessionSyncServiceProvider = Provider<SessionSyncService>(
  (ref) => SessionSyncService(ref),
);
