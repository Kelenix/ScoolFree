import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../offline/data/offline_pack_service.dart';
import '../domain/content_models.dart';

/// Résout un texte traduit depuis une liste de traductions imbriquées.
///
/// Priorité : langue demandée → français (fallback INTAKE) → première dispo.
/// Fonction pure (testable sans backend).
String resolveTranslation(
  List<dynamic>? translations,
  String key,
  String lang, {
  String fallback = '',
}) {
  if (translations == null || translations.isEmpty) return fallback;
  Map<String, dynamic>? pick;
  for (final t in translations.cast<Map<String, dynamic>>()) {
    if (t['lang'] == lang) {
      pick = t;
      break;
    }
  }
  pick ??= translations.cast<Map<String, dynamic>>().firstWhere(
        (t) => t['lang'] == 'fr',
        orElse: () => translations.first as Map<String, dynamic>,
      );
  return (pick[key] as String?) ?? fallback;
}

abstract class ContentRepository {
  /// Liste les métiers disponibles (présents en base), traduits.
  Future<List<ProfessionInfo>> fetchProfessions({String lang});

  /// Charge l'arbre d'un parcours (profession → niveaux → modules), traduit.
  Future<Parcours> fetchParcours(String professionSlug, {String lang = 'fr'});

  /// Charge la micro-leçon d'un module (cartes ordonnées), ou null s'il n'y en a pas.
  Future<LessonContent?> fetchLesson(String moduleId, {String lang = 'fr'});
}

class SupabaseContentRepository implements ContentRepository {
  SupabaseContentRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<ProfessionInfo>> fetchProfessions({String lang = 'fr'}) async {
    final rows = await _client
        .from('professions')
        .select('id, slug, sort_order, profession_translations(lang, name)')
        .eq('is_active', true)
        .order('sort_order', ascending: true);

    return [
      for (final r in rows as List)
        ProfessionInfo(
          id: r['id'] as String,
          slug: r['slug'] as String,
          name: resolveTranslation(
            r['profession_translations'] as List<dynamic>?,
            'name',
            lang,
            fallback: r['slug'] as String,
          ),
        ),
    ];
  }

  @override
  Future<Parcours> fetchParcours(String professionSlug,
      {String lang = 'fr'}) async {
    final professionRow = await _client
        .from('professions')
        .select('id, slug, profession_translations(lang, name)')
        .eq('slug', professionSlug)
        .maybeSingle();

    if (professionRow == null) {
      throw StateError('Parcours introuvable : $professionSlug');
    }

    final profession = ProfessionInfo(
      id: professionRow['id'] as String,
      slug: professionRow['slug'] as String,
      name: resolveTranslation(
        professionRow['profession_translations'] as List<dynamic>?,
        'name',
        lang,
        fallback: professionSlug,
      ),
    );

    final levelRows = await _client
        .from('levels')
        .select('id, code, sort_order')
        .eq('profession_id', profession.id)
        // ⚠️ Le client PostgREST Dart trie DESCENDANT par défaut → forcer ascending.
        .order('sort_order', ascending: true);

    if ((levelRows as List).isEmpty) {
      return Parcours(profession: profession, levels: const []);
    }

    final levelIds = levelRows.map((l) => l['id'] as String).toList();

    final moduleRows = await _client
        .from('modules')
        .select('id, slug, sort_order, level_id, module_translations(lang, title)')
        .inFilter('level_id', levelIds)
        .eq('is_active', true)
        .order('sort_order', ascending: true);

    // Regroupe les modules par niveau.
    final modulesByLevel = <String, List<ModuleInfo>>{};
    for (final m in moduleRows as List) {
      final levelId = m['level_id'] as String;
      modulesByLevel.putIfAbsent(levelId, () => []).add(
            ModuleInfo(
              id: m['id'] as String,
              slug: m['slug'] as String,
              sortOrder: (m['sort_order'] as num).toInt(),
              title: resolveTranslation(
                m['module_translations'] as List<dynamic>?,
                'title',
                lang,
                fallback: m['slug'] as String,
              ),
            ),
          );
    }

    final levels = [
      for (final l in levelRows)
        LevelWithModules(
          id: l['id'] as String,
          code: l['code'] as String,
          sortOrder: (l['sort_order'] as num).toInt(),
          modules: modulesByLevel[l['id']] ?? const [],
        ),
    ];

    return Parcours(profession: profession, levels: levels);
  }

  @override
  Future<LessonContent?> fetchLesson(String moduleId,
      {String lang = 'fr'}) async {
    final lessonRow = await _client
        .from('lessons')
        .select('id, duration_estimate_minutes, lesson_translations(lang, title)')
        .eq('module_id', moduleId)
        .order('sort_order', ascending: true)
        .limit(1)
        .maybeSingle();

    if (lessonRow == null) return null;

    final cardRows = await _client
        .from('lesson_cards')
        .select('card_order, type, lesson_card_translations(lang, content)')
        .eq('lesson_id', lessonRow['id'] as String)
        .order('card_order', ascending: true);

    final cards = [
      for (final c in cardRows as List)
        LessonCard(
          order: (c['card_order'] as num).toInt(),
          type: c['type'] as String,
          content: resolveTranslation(
            c['lesson_card_translations'] as List<dynamic>?,
            'content',
            lang,
          ),
        ),
    ];

    return LessonContent(
      title: resolveTranslation(
        lessonRow['lesson_translations'] as List<dynamic>?,
        'title',
        lang,
      ),
      durationMinutes:
          (lessonRow['duration_estimate_minutes'] as num?)?.toInt() ?? 3,
      cards: cards,
    );
  }
}

/// Décorateur hors-ligne : sert parcours et leçons depuis les packs téléchargés
/// quand disponibles, sinon délègue au réseau (Phase 6).
class OfflineAwareContentRepository implements ContentRepository {
  OfflineAwareContentRepository(this._network, this._packs);

  final ContentRepository _network;
  final OfflinePackService _packs;

  @override
  Future<List<ProfessionInfo>> fetchProfessions({String lang = 'fr'}) async {
    try {
      return await _network.fetchProfessions(lang: lang);
    } catch (_) {
      // Hors-ligne : au moins les métiers des packs téléchargés.
      final local = <ProfessionInfo>[];
      for (final slug in _packs.memorySlugs) {
        final pack = _packs.inMemory(slug);
        if (pack != null) local.add(pack.parcours.profession);
      }
      if (local.isNotEmpty) return local;
      rethrow;
    }
  }

  @override
  Future<Parcours> fetchParcours(String professionSlug,
      {String lang = 'fr'}) async {
    final pack = await _packs.load(professionSlug);
    if (pack != null) return pack.parcours;
    return _network.fetchParcours(professionSlug, lang: lang);
  }

  @override
  Future<LessonContent?> fetchLesson(String moduleId,
      {String lang = 'fr'}) async {
    final local = _packs.lessonForModule(moduleId);
    if (local != null) return local;
    return _network.fetchLesson(moduleId, lang: lang);
  }
}

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return OfflineAwareContentRepository(
    SupabaseContentRepository(ref.watch(supabaseClientProvider)),
    ref.watch(offlinePackServiceProvider),
  );
});
