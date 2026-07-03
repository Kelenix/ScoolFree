import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/onboarding/domain/orientation_quiz.dart';

void main() {
  test('au moins 6 questions d\'orientation (exigence INTAKE 5-7)', () {
    expect(kOrientationQuestions.length, greaterThanOrEqualTo(6));
    // Chaque question a au moins deux options et un identifiant unique.
    final ids = kOrientationQuestions.map((q) => q.id).toSet();
    expect(ids.length, kOrientationQuestions.length);
    for (final q in kOrientationQuestions) {
      expect(q.options.length, greaterThanOrEqualTo(2));
    }
  });

  test('recommandation front-end pour des réponses orientées web', () {
    // Options fortement pondérées front-end.
    final selected = {'creer_interfaces', 'html_css', 'site_ligne', 'navigateur'};
    expect(recommendProfession(selected), 'developpeur-web-front-end');
  });

  test('repli sur le parcours disponible même sans signal', () {
    expect(recommendProfession(const {}), kFallbackProfessionSlug);
  });

  test('ne recommande que des parcours disponibles au MVP', () {
    // Réponses orientées cybersécurité, mais seul le front-end est disponible.
    final selected = {'proteger_systemes', 'faille', 'reseau'};
    expect(kAvailableProfessionSlugs.contains(recommendProfession(selected)), isTrue);
  });
}
