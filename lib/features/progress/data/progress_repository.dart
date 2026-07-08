import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/supabase/supabase_providers.dart';

/// Persistance serveur de la progression (`public.user_progress`).
///
/// Opère sur un « snapshot » (Map colonne → valeur) produit/consommé par
/// [ProgressService], pour un miroir **sans perte** (streak, dernière activité,
/// semaine…), et non seulement les champs exposés par `ProgressState`.
abstract class ProgressRepository {
  /// Lit la progression serveur de l'utilisateur connecté (null si pas de
  /// session, ligne absente ou erreur réseau). Ne lève jamais.
  Future<Map<String, dynamic>?> fetch();

  /// Écrit (upsert) la progression de l'utilisateur connecté. Best-effort.
  Future<void> push(Map<String, dynamic> snapshot);
}

class SupabaseProgressRepository implements ProgressRepository {
  SupabaseProgressRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Map<String, dynamic>?> fetch() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    try {
      return await _client
          .from('user_progress')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
    } catch (e) {
      debugPrint('ScoolFree: lecture progression ignorée ($e).');
      return null;
    }
  }

  @override
  Future<void> push(Map<String, dynamic> snapshot) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await _client
          .from('user_progress')
          .upsert({'user_id': userId, ...snapshot});
    } catch (e) {
      debugPrint('ScoolFree: synchro progression ignorée ($e).');
    }
  }
}

/// Sans configuration Supabase, la synchro est neutralisée (local = vérité).
class NoopProgressRepository implements ProgressRepository {
  const NoopProgressRepository();

  @override
  Future<Map<String, dynamic>?> fetch() async => null;

  @override
  Future<void> push(Map<String, dynamic> snapshot) async {}
}

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  if (!Env.hasSupabaseConfig) return const NoopProgressRepository();
  return SupabaseProgressRepository(ref.watch(supabaseClientProvider));
});
