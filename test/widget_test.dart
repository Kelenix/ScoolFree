// Test de fumée : au premier lancement, l'app joue l'écran d'ouverture animé
// (logo + nom) puis affiche l'écran d'atterrissage (marque + CTA), qui précède
// l'onboarding puis la connexion. Vérifie l'assemblage app + routeur + i18n.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/app.dart';
import 'package:scoolfree/core/local/onboarding_store.dart';
import 'package:scoolfree/features/onboarding/presentation/landing_screen.dart';
import 'package:scoolfree/features/splash/presentation/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Premier lancement : splash animé puis écran d\'atterrissage',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const ScoolFreeApp(),
      ),
    );

    // 1) L'écran d'ouverture s'affiche d'abord (logo + nom animés).
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SplashScreen), findsOneWidget);

    // 2) Fin de l'animation (1400 ms) + pause de sortie (450 ms) → atterrissage.
    //    Pompage à durée fixe : les animations en boucle (mascotte, symboles)
    //    rendent `pumpAndSettle` inutilisable.
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(LandingScreen), findsOneWidget);
    expect(find.text('ScoolFree'), findsOneWidget);
  });
}
