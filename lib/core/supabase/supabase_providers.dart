import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Fournit le client Supabase déjà initialisé (voir `bootstrap()` dans main.dart).
///
/// L'initialisation réelle (`Supabase.initialize`) est faite au démarrage ; ce
/// provider expose simplement l'instance pour l'injection dans les repositories.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Flux de l'état d'authentification Supabase (connexion/déconnexion/refresh).
///
/// Utilisé par le routeur pour rediriger selon la session courante.
final authStateChangesProvider = StreamProvider<AuthState>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange;
});

/// Session courante (null si non connecté). Dérivé du flux d'auth.
final currentSessionProvider = Provider<Session?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  // On réévalue quand l'état d'auth change.
  ref.watch(authStateChangesProvider);
  return client.auth.currentSession;
});
