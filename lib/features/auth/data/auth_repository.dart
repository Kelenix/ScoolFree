import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_providers.dart';

/// Contrat d'accès à l'authentification (permet de tester les notifiers en
/// isolation via des implémentations factices).
abstract class AuthRepository {
  Session? get currentSession;
  User? get currentUser;
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  });
  Future<void> signInWithEmail({
    required String email,
    required String password,
  });
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
}

/// Implémentation Supabase (email/mot de passe pour Inc-1 ; Google réservé pour
/// plus tard). Ne contient aucune logique d'UI.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  Session? get currentSession => _auth.currentSession;

  @override
  User? get currentUser => _auth.currentUser;

  /// Inscription par email + mot de passe. Le profil `public.users` est créé
  /// automatiquement côté base (trigger `handle_new_user`).
  @override
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    await _auth.signUp(
      email: email,
      password: password,
      data: displayName == null ? null : {'full_name': displayName},
    );
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await _auth.resetPasswordForEmail(email);
  }

  /// Déconnexion : efface la session (et le token du stockage sécurisé).
  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository(ref.watch(supabaseClientProvider));
});
