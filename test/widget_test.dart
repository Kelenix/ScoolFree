// Test de fumée : au premier lancement, l'app affiche l'écran d'atterrissage
// (marque + CTA), qui précède l'onboarding puis la connexion. Vérifie
// l'assemblage app + routeur + i18n, indépendamment de la langue de test.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/app.dart';
import 'package:scoolfree/core/local/onboarding_store.dart';
import 'package:scoolfree/features/onboarding/presentation/landing_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Premier lancement : écran d\'atterrissage affiché',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const ScoolFreeApp(),
      ),
    );
    // Pompage à durée fixe : les animations en boucle (mascotte, symboles)
    // rendent `pumpAndSettle` inutilisable.
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(LandingScreen), findsOneWidget);
    expect(find.text('ScoolFree'), findsOneWidget);
  });
}
