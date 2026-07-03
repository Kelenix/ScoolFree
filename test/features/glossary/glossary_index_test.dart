import 'package:flutter_test/flutter_test.dart';
import 'package:scoolfree/features/glossary/application/glossary_index.dart';
import 'package:scoolfree/features/glossary/domain/glossary_models.dart';

void main() {
  final index = GlossaryIndex.fromTerms(const [
    GlossaryTerm(term: 'HTML', shortDefinition: 'Langage de balisage'),
    GlossaryTerm(term: 'API', shortDefinition: 'Interface de programmation'),
    GlossaryTerm(term: 'Balise', shortDefinition: 'Mot-clé entre chevrons'),
  ]);

  test('repère les termes (insensible à la casse) avec frontières de mot', () {
    final matches =
        index.pattern!.allMatches('Une balise HTML expose une api.').toList();
    final found = matches.map((m) => m.group(0)!.toLowerCase()).toSet();
    expect(found, {'balise', 'html', 'api'});
  });

  test('ne matche pas un terme à l\'intérieur d\'un mot', () {
    // "apish" ne doit pas déclencher "api".
    final matches = index.pattern!.allMatches('apish rapide').toList();
    expect(matches, isEmpty);
  });

  test('lookup retrouve le terme via sa forme minuscule', () {
    expect(index.lookup('Html')?.term, 'HTML');
    expect(index.lookup('inconnu'), isNull);
  });
}
