import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/local/onboarding_store.dart';
import 'core/supabase/secure_local_storage.dart';

/// Point d'entrée de ScoolFree.
///
/// Initialise Supabase uniquement si la configuration est fournie via
/// `--dart-define` (voir [Env]). En Phase 0, l'app peut se lancer sans backend
/// pour valider le design system ; les écrans métier (Phase 1) exigeront la
/// configuration.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Affichage bord à bord : l'app s'étend sous les barres système (statut en
  // haut, navigation en bas), rendues transparentes. Chaque écran gère ses
  // marges via SafeArea / MediaQuery padding.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    // Empêche Android d'ajouter un voile de contraste sur la barre de gestes.
    systemNavigationBarContrastEnforced: false,
  ));


  // Initialisation Supabase : locale et rapide (restaure la session du
  // Keystore). Les vérifications RÉSEAU de session sont faites plus tard,
  // pendant l'écran d'ouverture animé (voir validateStartupSession), pour ne
  // pas figer l'écran de lancement natif au démarrage.
  if (Env.hasSupabaseConfig) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      // La clé publique (« anon »/« publishable ») est protégée par les RLS ;
      // elle peut figurer dans le binaire. Jamais la clé service_role ici.
      publishableKey: Env.supabaseAnonKey,
      // Tokens de session stockés dans le Keychain/Keystore (jamais en clair).
      authOptions: FlutterAuthClientOptions(
        localStorage: SecureLocalStorage(),
        pkceAsyncStorage: SecureGotrueAsyncStorage(),
      ),
    );
  } else {
    debugPrint(
      'ScoolFree: configuration Supabase absente — démarrage en mode design '
      'system uniquement. Fournir SUPABASE_URL et SUPABASE_ANON_KEY via '
      '--dart-define pour activer le backend.',
    );
  }

  // Préférences locales (flag et choix d'onboarding) chargées avant le runApp
  // pour que le garde de navigation puisse les lire de façon synchrone.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const ScoolFreeApp(),
    ),
  );
}
