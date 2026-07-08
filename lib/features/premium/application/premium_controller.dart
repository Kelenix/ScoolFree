import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/onboarding_store.dart';
import '../../onboarding/data/profile_repository.dart';

/// État Premium de l'utilisateur (freemium, INTAKE 3.1).
///
/// MVP/dev : piloté par un flag local (activable via l'écran d'abonnement ou un
/// interrupteur de simulation dans les Paramètres). En Inc-18, l'intégration
/// RevenueCat mettra ce flag à jour selon l'abonnement réel ; en prod avec
/// session, on pourra aussi lire `users.is_premium`.
class PremiumController extends Notifier<bool> {
  static const _kActive = 'premium.active';
  static const _kUntil = 'premium.untilMs'; // Premium temporaire (essai/parrainage)

  bool _trialActive(int untilMs) =>
      untilMs > DateTime.now().millisecondsSinceEpoch;

  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final active = prefs.getBool(_kActive) ?? false;
    return active || _trialActive(prefs.getInt(_kUntil) ?? 0);
  }

  /// Abonnement (simulé en dev ; RevenueCat en Inc-18).
  void setActive(bool active) {
    ref.read(sharedPreferencesProvider).setBool(_kActive, active);
    _recompute();
  }

  /// Offre un Premium **temporaire** (ex. 3 jours de parrainage). Cumulable.
  void grantTrial(Duration duration) {
    final prefs = ref.read(sharedPreferencesProvider);
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final existing = prefs.getInt(_kUntil) ?? 0;
    final base = existing > nowMs ? existing : nowMs;
    prefs.setInt(_kUntil, base + duration.inMilliseconds);
    _recompute();
  }

  void _recompute() {
    final prefs = ref.read(sharedPreferencesProvider);
    final active = prefs.getBool(_kActive) ?? false;
    state = active || _trialActive(prefs.getInt(_kUntil) ?? 0);
    // Miroir serveur (`users.is_premium`) — best-effort, sans session : no-op.
    ref.read(profileRepositoryProvider).setPremium(state);
  }

  /// Applique un statut Premium **lu depuis le serveur** à la connexion, sans
  /// le re-pousser (évite une boucle). N'écrase pas un essai local encore actif.
  void applyRemote(bool remoteActive) {
    if (!remoteActive) return;
    ref.read(sharedPreferencesProvider).setBool(_kActive, true);
    state = true;
  }
}

/// `true` si l'utilisateur est Premium (vies illimitées, niveaux avancés, etc.).
final premiumProvider =
    NotifierProvider<PremiumController, bool>(PremiumController.new);
