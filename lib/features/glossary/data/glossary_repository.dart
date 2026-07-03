import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../content/data/content_repository.dart' show resolveTranslation;
import '../domain/glossary_models.dart';

abstract class GlossaryRepository {
  Future<List<GlossaryTerm>> fetchAll({String lang});
}

class SupabaseGlossaryRepository implements GlossaryRepository {
  SupabaseGlossaryRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<List<GlossaryTerm>> fetchAll({String lang = 'fr'}) async {
    final rows = await _client
        .from('glossary')
        .select(
            'term_key, glossary_translations(lang, term, short_definition, concrete_example)')
        .order('term_key', ascending: true);

    final terms = <GlossaryTerm>[
      for (final r in rows as List)
        () {
          final tr = r['glossary_translations'] as List<dynamic>?;
          final example =
              resolveTranslation(tr, 'concrete_example', lang);
          return GlossaryTerm(
            term: resolveTranslation(tr, 'term', lang,
                fallback: r['term_key'] as String),
            shortDefinition:
                resolveTranslation(tr, 'short_definition', lang),
            concreteExample: example.isEmpty ? null : example,
          );
        }(),
    ];
    // Tri alphabétique lisible (insensible à la casse).
    terms.sort(
        (a, b) => a.term.toLowerCase().compareTo(b.term.toLowerCase()));
    return terms;
  }
}

final glossaryRepositoryProvider = Provider<GlossaryRepository>((ref) {
  return SupabaseGlossaryRepository(ref.watch(supabaseClientProvider));
});

/// Tous les termes du glossaire (chargés une fois, gardés en cache).
final glossaryProvider = FutureProvider<List<GlossaryTerm>>((ref) async {
  return ref.watch(glossaryRepositoryProvider).fetchAll(lang: 'fr');
});
