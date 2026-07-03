import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/env.dart';

/// Vérifications de session au démarrage, exécutées **pendant** l'écran
/// d'ouverture animé (jamais dans `main()` : sinon l'écran natif resterait figé
/// le temps de l'appel réseau).
///
/// - Valide la session restaurée du stockage local auprès de Supabase et la
///   purge si le compte a été supprimé côté serveur (un compte inexistant
///   n'entre pas dans l'app).
/// - En dev (`devSkipAuth`), tente une session anonyme pour lire le vrai contenu.
///
/// Ne lève jamais : en cas d'échec réseau, on conserve l'état courant.
Future<void> validateStartupSession() async {
  if (!Env.hasSupabaseConfig) return;
  final auth = Supabase.instance.client.auth;

  if (auth.currentSession != null) {
    try {
      await auth.getUser().timeout(const Duration(seconds: 6));
    } on AuthException catch (e) {
      final status = int.tryParse(e.statusCode ?? '');
      if (status == 401 || status == 403 || status == 404) {
        debugPrint('ScoolFree: session locale invalide ($status) — purge.');
        await auth.signOut(scope: SignOutScope.local);
      }
    } catch (_) {
      // Hors-ligne / timeout : on conserve la session (packs hors-ligne
      // utilisables) ; revérification au prochain démarrage connecté.
    }
  }

  if (Env.devSkipAuth && auth.currentSession == null) {
    try {
      await auth.signInAnonymously();
    } catch (e) {
      debugPrint(
        'ScoolFree (dev) : session anonyme indisponible ($e). Entrée dans '
        'l\'app sans session ; active « Anonymous sign-ins » dans Supabase '
        'pour charger le vrai contenu.',
      );
    }
  }
}
