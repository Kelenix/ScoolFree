import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/onboarding_store.dart';
import '../../onboarding/data/profile_repository.dart';
import '../domain/public_profile.dart';

/// Réglages de profil public de l'utilisateur courant : opt-in maître +
/// visibilité granulaire (parcours, badges, rang, stats) + code partageable.
class VisibilityState {
  const VisibilityState({
    required this.isPublic,
    required this.showParcours,
    required this.showBadges,
    required this.showRank,
    required this.showStats,
    required this.code,
  });

  final bool isPublic;
  final bool showParcours;
  final bool showBadges;
  final bool showRank;
  final bool showStats;
  final String code;

  VisibilityState copyWith({
    bool? isPublic,
    bool? showParcours,
    bool? showBadges,
    bool? showRank,
    bool? showStats,
    String? code,
  }) =>
      VisibilityState(
        isPublic: isPublic ?? this.isPublic,
        showParcours: showParcours ?? this.showParcours,
        showBadges: showBadges ?? this.showBadges,
        showRank: showRank ?? this.showRank,
        showStats: showStats ?? this.showStats,
        code: code ?? this.code,
      );
}

/// Pilote les réglages de profil public. Miroir local (prefs) pour un affichage
/// immédiat/hors-ligne ; chaque changement est poussé au serveur (best-effort),
/// et l'état est hydraté depuis le serveur à la connexion.
class VisibilityController extends Notifier<VisibilityState> {
  static const _kPublic = 'public.isPublic';
  static const _kParcours = 'public.showParcours';
  static const _kBadges = 'public.showBadges';
  static const _kRank = 'public.showRank';
  static const _kStats = 'public.showStats';
  static const _kCode = 'public.code';

  @override
  VisibilityState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return VisibilityState(
      isPublic: prefs.getBool(_kPublic) ?? false,
      showParcours: prefs.getBool(_kParcours) ?? true,
      showBadges: prefs.getBool(_kBadges) ?? true,
      showRank: prefs.getBool(_kRank) ?? true,
      showStats: prefs.getBool(_kStats) ?? true,
      code: prefs.getString(_kCode) ?? '',
    );
  }

  Future<void> _persistAndSync(VisibilityState s) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kPublic, s.isPublic);
    await prefs.setBool(_kParcours, s.showParcours);
    await prefs.setBool(_kBadges, s.showBadges);
    await prefs.setBool(_kRank, s.showRank);
    await prefs.setBool(_kStats, s.showStats);
    state = s;
    await ref.read(profileRepositoryProvider).updateVisibility(
          isPublic: s.isPublic,
          showParcours: s.showParcours,
          showBadges: s.showBadges,
          showRank: s.showRank,
          showStats: s.showStats,
        );
  }

  void setPublic(bool v) => _persistAndSync(state.copyWith(isPublic: v));
  void setShowParcours(bool v) =>
      _persistAndSync(state.copyWith(showParcours: v));
  void setShowBadges(bool v) => _persistAndSync(state.copyWith(showBadges: v));
  void setShowRank(bool v) => _persistAndSync(state.copyWith(showRank: v));
  void setShowStats(bool v) => _persistAndSync(state.copyWith(showStats: v));

  /// Applique les réglages lus depuis le serveur à la connexion (n'écrit pas en
  /// retour au serveur — évite une boucle). Le serveur fait autorité.
  Future<void> hydrateFromRemote(RemoteProfile p) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kPublic, p.isPublic);
    await prefs.setBool(_kParcours, p.showParcours);
    await prefs.setBool(_kBadges, p.showBadges);
    await prefs.setBool(_kRank, p.showRank);
    await prefs.setBool(_kStats, p.showStats);
    if (p.publicCode != null) await prefs.setString(_kCode, p.publicCode!);
    state = VisibilityState(
      isPublic: p.isPublic,
      showParcours: p.showParcours,
      showBadges: p.showBadges,
      showRank: p.showRank,
      showStats: p.showStats,
      code: p.publicCode ?? state.code,
    );
  }
}

final visibilityControllerProvider =
    NotifierProvider<VisibilityController, VisibilityState>(
        VisibilityController.new);

/// Charge le profil public d'un autre utilisateur par son code (null si privé /
/// inconnu / hors-ligne).
final publicProfileProvider =
    FutureProvider.family<PublicProfile?, String>((ref, code) {
  return ref.read(profileRepositoryProvider).fetchPublicProfile(code);
});
