import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/supabase/supabase_providers.dart';

/// Écrit le profil utilisateur côté serveur (`public.users`).
abstract class ProfileRepository {
  /// Persiste les choix d'onboarding sur le profil de l'utilisateur connecté.
  /// Best-effort : sans session, ne fait rien (la source de vérité locale suffit
  /// en dev). Ne lève jamais : les échecs réseau ne bloquent pas l'onboarding.
  Future<void> saveOnboarding({
    required int dailyGoalMinutes,
    required String startingLevelCode,
    required String recommendedProfessionSlug,
  });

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

      await _client.from('users').update({
        'daily_goal_minutes': dailyGoalMinutes,
        'starting_level_code': startingLevelCode,
        'recommended_profession_id': profession?['id'],
        'onboarding_completed': true,
      }).eq('id', userId);
    } catch (e) {
      // Best-effort : on n'interrompt pas l'onboarding pour un souci réseau/RLS.
      debugPrint('ScoolFree: synchro profil onboarding ignorée ($e).');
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
  Future<void> updateDisplayName(String name) async {}
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (!Env.hasSupabaseConfig) return const NoopProfileRepository();
  return SupabaseProfileRepository(ref.watch(supabaseClientProvider));
});
