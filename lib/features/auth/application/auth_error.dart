import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Traduit une erreur d'authentification en message court et clair (FR).
///
/// On ne divulgue jamais si un email existe (anti-énumération) : les erreurs de
/// connexion restent génériques.
String authErrorMessage(Object error) {
  if (error is GoogleSignInException) {
    return 'Connexion Google impossible. Réessaie ou utilise ton email.';
  }
  if (error is AuthException) {
    final code = error.code;
    final message = error.message.toLowerCase();

    if (code == 'invalid_credentials' ||
        message.contains('invalid login credentials')) {
      return 'Email ou mot de passe incorrect.';
    }
    if (code == 'user_already_exists' ||
        message.contains('already registered')) {
      return 'Un compte existe déjà avec cet email.';
    }
    if (code == 'weak_password' || message.contains('password')) {
      return 'Mot de passe trop faible (6 caractères minimum).';
    }
    if (code == 'over_email_send_rate_limit' ||
        message.contains('rate limit')) {
      return 'Trop de tentatives. Réessaie dans quelques minutes.';
    }
    if (code == 'email_not_confirmed' ||
        message.contains('email not confirmed')) {
      return 'Confirme d\'abord ton email via le lien reçu.';
    }
    return error.message;
  }
  return 'Une erreur est survenue. Vérifie ta connexion et réessaie.';
}
