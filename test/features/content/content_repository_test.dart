import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/content/data/content_repository.dart';

void main() {
  group('resolveTranslation', () {
    final translations = [
      {'lang': 'fr', 'title': 'Titre FR'},
      {'lang': 'en', 'title': 'EN Title'},
    ];

    test('choisit la langue demandée', () {
      expect(resolveTranslation(translations, 'title', 'en'), 'EN Title');
    });

    test('fallback vers le français si la langue manque', () {
      expect(resolveTranslation(translations, 'title', 'es'), 'Titre FR');
    });

    test('retourne le fallback si aucune traduction', () {
      expect(
        resolveTranslation(const [], 'title', 'fr', fallback: 'x'),
        'x',
      );
      expect(
        resolveTranslation(null, 'title', 'fr', fallback: 'x'),
        'x',
      );
    });

    test('première dispo si ni langue ni français', () {
      final only = [
        {'lang': 'es', 'title': 'Solo ES'}
      ];
      expect(resolveTranslation(only, 'title', 'en'), 'Solo ES');
    });
  });
}
