import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/glossary_repository.dart';
import '../domain/glossary_models.dart';

/// Index de recherche du glossaire : table de correspondance (terme minuscule →
/// terme) + expression régulière unique pour repérer les termes dans un texte.
class GlossaryIndex {
  const GlossaryIndex({required this.byKey, required this.pattern});

  final Map<String, GlossaryTerm> byKey;
  final RegExp? pattern;

  GlossaryTerm? lookup(String matched) => byKey[matched.toLowerCase().trim()];

  bool get isEmpty => byKey.isEmpty;

  /// Construit l'index (table + regex unique) à partir des termes. Fonction pure.
  factory GlossaryIndex.fromTerms(List<GlossaryTerm> terms) {
    final byKey = <String, GlossaryTerm>{};
    for (final t in terms) {
      final key = t.term.toLowerCase().trim();
      if (key.isNotEmpty) byKey.putIfAbsent(key, () => t);
    }
    if (byKey.isEmpty) return const GlossaryIndex(byKey: {}, pattern: null);

    // Termes les plus longs d'abord → priorité aux expressions composées.
    final keys = byKey.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    final escaped = keys.map(RegExp.escape).join('|');
    // Frontières « mot » unicode (lettres/chiffres) autour du terme.
    final pattern = RegExp(
      '(?<![\\p{L}\\p{N}])($escaped)(?![\\p{L}\\p{N}])',
      caseSensitive: false,
      unicode: true,
    );
    return GlossaryIndex(byKey: byKey, pattern: pattern);
  }
}

/// Construit l'index à partir de tous les termes (une seule regex, efficace).
final glossaryIndexProvider = FutureProvider<GlossaryIndex>((ref) async {
  final terms = await ref.watch(glossaryProvider.future);
  return GlossaryIndex.fromTerms(terms);
});
