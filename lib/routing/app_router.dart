import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/env.dart';
import '../core/local/onboarding_store.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/sign_up_screen.dart';
import '../features/challenge/presentation/challenge_screen.dart';
import '../features/content/domain/content_models.dart';
import '../features/content/presentation/catalogue_screen.dart';
import '../features/content/presentation/lesson_screen.dart';
import '../features/content/presentation/parcours_screen.dart';
import '../features/glossary/presentation/glossary_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/league/presentation/league_screen.dart';
import '../features/onboarding/presentation/landing_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/premium/presentation/paywall_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/quiz/domain/quiz_models.dart';
import '../features/quiz/presentation/quiz_screen.dart';
import '../features/referral/presentation/referral_screen.dart';
import '../features/review/application/spaced_repetition_controller.dart';
import '../features/settings/presentation/legal_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/social/presentation/public_profile_screen.dart';
import '../features/splash/presentation/splash_screen.dart';
import 'scaffold_with_nav.dart';

const _authLocations = {'/sign-in', '/sign-up', '/forgot-password'};

/// Session courante, sans planter si Supabase n'est pas initialisé (mode design
/// system sans config backend, ou tests).
Session? _safeSession() {
  if (!Env.hasSupabaseConfig) return null;
  try {
    return Supabase.instance.client.auth.currentSession;
  } catch (_) {
    return null;
  }
}

/// Transition commune des écrans plein écran : glissement montant + fondu,
/// cohérente sur toute l'app (plus douce que le défaut Material).
CustomTransitionPage<void> _slideFadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Fournit le routeur applicatif (go_router) avec gardes d'authentification.
///
/// - Non connecté → redirigé vers `/sign-in` (sauf sur les écrans d'auth).
/// - Connecté sur un écran d'auth → redirigé vers `/`.
/// Le `refreshListenable` réévalue les redirections à chaque changement de session.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefreshListenable();
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      final loc = state.matchedLocation;
      // L'écran d'ouverture animé joue toujours ; il quitte vers /home et le
      // garde ci-dessous choisit alors la vraie destination.
      if (loc == '/splash') return null;
      // Ancienne racine ou lien inconnu vers '/' → accueil.
      if (loc == '/') return '/home';
      final goingToAuth = _authLocations.contains(loc);
      final onboardingDone = ref.read(onboardingStoreProvider).isCompleted;

      // 1) Première utilisation : écran d'atterrissage, puis onboarding.
      //    La connexion reste accessible via « J'ai déjà un compte ».
      if (!onboardingDone) {
        final allowed = loc == '/landing' || loc == '/onboarding' || goingToAuth;
        return allowed ? null : '/landing';
      }

      // 2) Onboarding terminé → connexion (branchée en prod ; contournée en dev
      //    via `devSkipAuth`).
      final loggedIn = Env.devSkipAuth || _safeSession() != null;
      if (!loggedIn) return goingToAuth ? null : '/sign-in';

      // 3) Connecté et onboardé → app (jamais bloqué sur landing/onboarding/auth).
      if (loc == '/landing' || loc == '/onboarding' || goingToAuth) {
        return '/home';
      }
      return null;
    },
    routes: [
      // --- Écran d'ouverture animé ---
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      // --- Écrans hors coquille (plein écran) : auth & onboarding ---
      GoRoute(
        path: '/sign-in',
        name: 'signIn',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/sign-up',
        name: 'signUp',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/landing',
        name: 'landing',
        builder: (context, state) => const LandingScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      // --- Écrans plein écran par-dessus la barre de navigation ---
      GoRoute(
        path: '/module/:id',
        name: 'module',
        pageBuilder: (context, state) => _slideFadePage(
          state,
          LessonScreen(
            moduleId: state.pathParameters['id']!,
            moduleTitle: (state.extra as ModuleInfo?)?.title,
          ),
        ),
      ),
      GoRoute(
        path: '/module/:id/quiz',
        name: 'quiz',
        pageBuilder: (context, state) => _slideFadePage(
          state,
          QuizScreen(
            moduleId: state.pathParameters['id']!,
            moduleTitle: (state.extra as ModuleInfo?)?.title,
          ),
        ),
      ),
      GoRoute(
        path: '/review',
        name: 'review',
        pageBuilder: (context, state) => _slideFadePage(
          state,
          QuizScreen(reviewQuestionIds: ref.read(dueReviewIdsProvider)),
        ),
      ),
      GoRoute(
        path: '/challenge',
        name: 'challenge',
        pageBuilder: (context, state) =>
            _slideFadePage(state, const ChallengeScreen()),
      ),
      GoRoute(
        path: '/league',
        name: 'league',
        pageBuilder: (context, state) =>
            _slideFadePage(state, const LeagueScreen()),
      ),
      GoRoute(
        path: '/premium',
        name: 'premium',
        pageBuilder: (context, state) =>
            _slideFadePage(state, const PaywallScreen()),
      ),
      GoRoute(
        path: '/catalogue',
        name: 'catalogue',
        pageBuilder: (context, state) =>
            _slideFadePage(state, const CatalogueScreen()),
      ),
      GoRoute(
        path: '/referral',
        name: 'referral',
        pageBuilder: (context, state) =>
            _slideFadePage(state, const ReferralScreen()),
      ),
      GoRoute(
        path: '/challenge/quiz',
        name: 'challengeQuiz',
        pageBuilder: (context, state) {
          final (questions, weekKey) =
              state.extra as (List<QuizQuestion>, String);
          return _slideFadePage(
            state,
            QuizScreen(
              preloadedQuestions: questions,
              challengeWeekKey: weekKey,
            ),
          );
        },
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        pageBuilder: (context, state) =>
            _slideFadePage(state, const SettingsScreen()),
      ),
      GoRoute(
        path: '/u/:code',
        name: 'publicProfile',
        pageBuilder: (context, state) => _slideFadePage(
          state,
          PublicProfileScreen(code: state.pathParameters['code']!),
        ),
      ),
      GoRoute(
        path: '/legal/:kind',
        name: 'legal',
        pageBuilder: (context, state) => _slideFadePage(
          state,
          LegalScreen(kind: state.pathParameters['kind']!),
        ),
      ),
      // --- Coquille avec barre de navigation basse (onglets à état conservé) ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ScaffoldWithNav(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/home',
              name: 'home',
              builder: (context, state) => const HomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/parcours',
              name: 'parcours',
              builder: (context, state) => const ParcoursScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/glossary',
              name: 'glossary',
              builder: (context, state) => const GlossaryScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ]),
        ],
      ),
    ],
  );
});

/// Écoute le flux d'authentification Supabase et notifie go_router pour qu'il
/// réévalue les redirections (connexion / déconnexion / refresh).
class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable() {
    if (Env.hasSupabaseConfig) {
      try {
        _sub = Supabase.instance.client.auth.onAuthStateChange
            .listen((_) => notifyListeners());
      } catch (_) {
        // Supabase non initialisé : aucune écoute (mode sans backend).
      }
    }
  }

  StreamSubscription<AuthState>? _sub;

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }
}
