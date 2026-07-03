import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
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

  /// Connexion Google native. Ne fait rien si l'utilisateur annule le sélecteur.
  Future<void> signInWithGoogle();
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
}

/// Implémentation Supabase (email/mot de passe + Google natif).
/// Ne contient aucune logique d'UI.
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

  /// Connexion Google **native** (sélecteur de compte Android) : on récupère un
  /// `idToken` signé par Google puis Supabase le valide (`signInWithIdToken`).
  /// Nécessite le client OAuth « Application Web » comme `serverClientId`
  /// (le même que celui configuré dans Supabase → Auth → Google).
  @override
  Future<void> signInWithGoogle() async {
    await _ensureGoogleInitialized();
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      // Annulation par l'utilisateur : pas une erreur, on reste sur l'écran.
      if (e.code == GoogleSignInExceptionCode.canceled) return;
      rethrow;
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const AuthException('Jeton Google introuvable.');
    }
    await _auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
    );
  }

  static bool _googleInitialized = false;

  static Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: Env.googleWebClientId,
    );
    _googleInitialized = true;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await _auth.resetPasswordForEmail(email);
  }

  /// Déconnexion : efface la session (et le token du stockage sécurisé), et
  /// détache le compte Google pour que le sélecteur réapparaisse la fois suivante.
  @override
  Future<void> signOut() async {
    if (_googleInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Best effort : la session Supabase est la source de vérité.
      }
    }
    await _auth.signOut();
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository(ref.watch(supabaseClientProvider));
});
