/// Configuration d'environnement de l'application.
///
/// Les valeurs sensibles (URL et clé anon Supabase) ne sont **jamais** codées en
/// dur ni committées. Elles sont injectées au build/run via `--dart-define` :
///
/// ```
/// flutter run \
///   --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=eyJ...
/// ```
///
/// La clé `anon` est publique par nature (protégée par les policies RLS) : elle
/// peut figurer dans le binaire. La clé `service_role`, elle, ne doit JAMAIS être
/// embarquée côté client — elle vit uniquement dans les Edge Functions/serveur.
class Env {
  const Env._();

  /// URL du projet Supabase (ex. `https://xxxx.supabase.co`).
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Clé publique `anon` du projet Supabase.
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Vrai si la configuration Supabase est présente et exploitable.
  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// **DÉVELOPPEMENT UNIQUEMENT.** Si vrai, l'app **contourne l'écran de connexion**
  /// (le garde de navigation considère l'utilisateur comme connecté) afin de
  /// travailler sur les fonctionnalités sans câbler l'auth.
  ///
  /// En bonus, si la config Supabase est présente, l'app tente aussi une session
  /// **anonyme** (pour lire le vrai contenu protégé par RLS) ; si le provider
  /// anonyme est désactivé côté Supabase, on entre quand même dans l'app.
  ///
  /// À laisser à `false` en production : l'auth email/Google reprend la main.
  static const bool devSkipAuth = bool.fromEnvironment('DEV_SKIP_AUTH');

  /// Clé API **publique** RevenueCat (par plateforme : Google/Apple). Injectée
  /// via `--dart-define=REVENUECAT_API_KEY=...`. Vide → RevenueCat désactivé,
  /// l'app retombe sur l'abonnement simulé (dev).
  static const String revenueCatApiKey =
      String.fromEnvironment('REVENUECAT_API_KEY');

  static bool get hasRevenueCat => revenueCatApiKey.isNotEmpty;

  /// Client ID OAuth **« Application Web »** du projet Google Cloud (public,
  /// `xxxx.apps.googleusercontent.com`). Requis par Google Sign-In natif pour
  /// obtenir un `idToken` que Supabase sait valider (`serverClientId`).
  /// Vide → le bouton Google est masqué (le client Android, lui, est identifié
  /// par package + SHA-1, rien à embarquer).
  static const String googleWebClientId =
      String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

  static bool get hasGoogleSignIn => googleWebClientId.isNotEmpty;
}
