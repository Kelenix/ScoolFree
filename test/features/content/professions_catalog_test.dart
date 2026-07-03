import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/content/domain/professions_catalog.dart';
import 'package:scoolfree/features/onboarding/domain/orientation_quiz.dart';

void main() {
  test('les 8 métiers de l\'INTAKE sont au catalogue, slugs uniques', () {
    expect(kProfessionsCatalog.length, 8);
    final slugs = kProfessionsCatalog.map((p) => p.slug).toSet();
    expect(slugs.length, 8);
  });

  test('professionDisplayName résout le nom, repli sur le slug', () {
    expect(professionDisplayName('developpeur-backend'), 'Développeur Backend');
    expect(professionDisplayName('inconnu-xyz'), 'inconnu-xyz');
  });

  test('les métiers disponibles figurent tous au catalogue', () {
    for (final slug in kAvailableProfessionSlugs) {
      expect(professionMeta(slug), isNotNull,
          reason: '$slug doit être dans le catalogue');
    }
  });
}
