import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return SupabaseProfileRepository(ref.watch(supabaseClientProvider));
});
