import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../social/domain/public_profile.dart';

/// Instantané du profil serveur (`public.users`) lu à la connexion, pour
/// réconcilier l'état local avec la base (restauration après réinstallation /
/// nouvel appareil).
class RemoteProfile {
  const RemoteProfile({
    required this.onboardingCompleted,
    required this.dailyGoalMinutes,
    required this.startingLevelCode,
    required this.recommendedProfessionSlug,
    required this.isPremium,
    this.isPublic = false,
    this.showParcours = true,
    this.showBadges = true,
    this.showRank = true,
    this.showStats = true,
    this.publicCode,
  });

  final bool onboardingCompleted;
  final int dailyGoalMinutes;
  final String? startingLevelCode;
  final String? recommendedProfessionSlug;
  final bool isPremium;

  // Profil public (Inc-24).
  final bool isPublic;
  final bool showParcours;
  final bool showBadges;
  final bool showRank;
  final bool showStats;
  final String? publicCode;
}

/// Écrit et lit le profil utilisateur côté serveur (`public.users`).
abstract class ProfileRepository {
  /// Persiste les choix d'onboarding sur le profil de l'utilisateur connecté.
  /// Best-effort : sans session, ne fait rien. Ne lève jamais.
  Future<void> saveOnboarding({
    required int dailyGoalMinutes,
    required String startingLevelCode,
    required String recommendedProfessionSlug,
  });

  /// Met à jour le statut Premium (`users.is_premium`). Best-effort.
  Future<void> setPremium(bool isPremium);

  /// Met à jour les réglages de profil public (opt-in + visibilité granulaire).
  /// Best-effort.
  Future<void> updateVisibility({
    required bool isPublic,
    required bool showParcours,
    required bool showBadges,
    required bool showRank,
    required bool showStats,
  });

  /// Lit le profil public d'un autre utilisateur via son code (RPC serveur).
  /// Renvoie null si le code est inconnu, le profil non public, ou hors-ligne.
  Future<PublicProfile?> fetchPublicProfile(String code);

  /// Lit le profil serveur de l'utilisateur connecté (null si pas de session ou
  /// erreur réseau). Ne lève jamais.
  Future<RemoteProfile?> fetchProfile();

  /// Propage un changement de nom vers le compte (métadonnées auth + profil
  /// `public.users`). Best-effort : sans session ou hors-ligne, ne lève pas.
  Future<void> updateDisplayName(String name);
}

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> saveOnboarding({
    required int dailyGoalMinutes,
    required String startingLevelCode,
    required String recommendedProfessionSlug,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return; // pas de session → rien à synchroniser

    try {
      final profession = await _client
          .from('professions')
          .select('id')
          .eq('slug', recommendedProfessionSlug)
          .maybeSingle();

      // upsert : robuste même si la ligne (normalement créée par le trigger
      // handle_new_user) n'existe pas encore.
      await _client.from('users').upsert({
        'id': userId,
        'daily_goal_minutes': dailyGoalMinutes,
        'starting_level_code': startingLevelCode,
        'recommended_profession_id': profession?['id'],
        'onboarding_completed': true,
      });
    } catch (e) {
      debugPrint('ScoolFree: synchro profil onboarding ignorée ($e).');
    }
  }

  @override
  Future<void> setPremium(bool isPremium) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await _client
          .from('users')
          .update({'is_premium': isPremium}).eq('id', userId);
    } catch (e) {
      debugPrint('ScoolFree: synchro premium ignorée ($e).');
    }
  }

  @override
  Future<void> updateVisibility({
    required bool isPublic,
    required bool showParcours,
    required bool showBadges,
    required bool showRank,
    required bool showStats,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await _client.from('users').update({
        'is_public': isPublic,
        'public_show_parcours': showParcours,
        'public_show_badges': showBadges,
        'public_show_rank': showRank,
        'public_show_stats': showStats,
      }).eq('id', userId);
    } catch (e) {
      debugPrint('ScoolFree: synchro visibilité ignorée ($e).');
    }
  }

  @override
  Future<PublicProfile?> fetchPublicProfile(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return null;
    try {
      final data =
          await _client.rpc('get_public_profile', params: {'p_code': trimmed});
      if (data is Map<String, dynamic>) return PublicProfile.fromRpc(data);
      return null; // code inconnu ou profil privé (RPC renvoie null)
    } catch (e) {
      debugPrint('ScoolFree: lecture profil public ignorée ($e).');
      return null;
    }
  }

  @override
  Future<RemoteProfile?> fetchProfile() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    try {
      final row = await _client
          .from('users')
          .select(
              'daily_goal_minutes, starting_level_code, is_premium, '
              'onboarding_completed, is_public, public_show_parcours, '
              'public_show_badges, public_show_rank, public_show_stats, '
              'public_code, professions:recommended_profession_id(slug)')
          .eq('id', userId)
          .maybeSingle();
      if (row == null) return null;
      final profession = row['professions'];
      return RemoteProfile(
        onboardingCompleted: row['onboarding_completed'] as bool? ?? false,
        dailyGoalMinutes: (row['daily_goal_minutes'] as num?)?.toInt() ?? 10,
        startingLevelCode: row['starting_level_code'] as String?,
        recommendedProfessionSlug:
            profession is Map ? profession['slug'] as String? : null,
        isPremium: row['is_premium'] as bool? ?? false,
        isPublic: row['is_public'] as bool? ?? false,
        showParcours: row['public_show_parcours'] as bool? ?? true,
        showBadges: row['public_show_badges'] as bool? ?? true,
        showRank: row['public_show_rank'] as bool? ?? true,
        showStats: row['public_show_stats'] as bool? ?? true,
        publicCode: row['public_code'] as String?,
      );
    } catch (e) {
      debugPrint('ScoolFree: lecture profil ignorée ($e).');
      return null;
    }
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final userId = _client.auth.currentUser?.id;
    final trimmed = name.trim();
    if (userId == null || trimmed.isEmpty) return;

    try {
      // Les métadonnées auth font autorité (relues à chaque connexion).
      await _client.auth.updateUser(
        UserAttributes(data: {'full_name': trimmed}),
      );
      await _client
          .from('users')
          .update({'display_name': trimmed}).eq('id', userId);
    } catch (e) {
      debugPrint('ScoolFree: synchro du nom ignorée ($e).');
    }
  }
}

/// Sans configuration Supabase (run sans `--dart-define-from-file`), la
/// synchronisation est neutralisée : la persistance locale reste la source de
/// vérité et l'onboarding se termine sans erreur.
class NoopProfileRepository implements ProfileRepository {
  const NoopProfileRepository();

  @override
  Future<void> saveOnboarding({
    required int dailyGoalMinutes,
    required String startingLevelCode,
    required String recommendedProfessionSlug,
  }) async {}

  @override
  Future<void> setPremium(bool isPremium) async {}

  @override
  Future<void> updateVisibility({
    required bool isPublic,
    required bool showParcours,
    required bool showBadges,
    required bool showRank,
    required bool showStats,
  }) async {}

  @override
  Future<PublicProfile?> fetchPublicProfile(String code) async => null;

  @override
  Future<RemoteProfile?> fetchProfile() async => null;

  @override
  Future<void> updateDisplayName(String name) async {}
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (!Env.hasSupabaseConfig) return const NoopProfileRepository();
  return SupabaseProfileRepository(ref.watch(supabaseClientProvider));
});
