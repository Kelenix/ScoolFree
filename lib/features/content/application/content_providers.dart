import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/local/onboarding_store.dart';
import '../../onboarding/domain/orientation_quiz.dart';
import '../data/content_repository.dart';
import '../domain/content_models.dart';

/// Slug du parcours recommandé (issu de l'onboarding), avec repli MVP.
final recommendedProfessionSlugProvider = Provider<String>((ref) {
  return ref.watch(onboardingStoreProvider).recommendedProfessionSlug ??
      kFallbackProfessionSlug;
});

/// Parcours **actif** (celui affiché/étudié). Par défaut = le recommandé, mais
/// modifiable via le catalogue (Phase 4, multi-métiers).
class ActiveProfessionController extends Notifier<String> {
  static const _key = 'profession.active';

  @override
  String build() {
    final stored = ref.watch(sharedPreferencesProvider).getString(_key);
    if (stored != null && stored.isNotEmpty) return stored;
    return ref.watch(recommendedProfessionSlugProvider);
  }

  void setActive(String slug) {
    ref.read(sharedPreferencesProvider).setString(_key, slug);
    state = slug;
  }
}

final activeProfessionProvider =
    NotifierProvider<ActiveProfessionController, String>(
        ActiveProfessionController.new);

/// Liste des métiers disponibles en base (catalogue navigable).
final professionsProvider =
    FutureProvider.autoDispose<List<ProfessionInfo>>((ref) async {
  return ref.watch(contentRepositoryProvider).fetchProfessions(lang: 'fr');
});

/// Arbre du parcours **actif**, chargé depuis Supabase (traduit).
final parcoursProvider = FutureProvider.autoDispose<Parcours>((ref) async {
  final slug = ref.watch(activeProfessionProvider);
  // TODO(i18n) : brancher la langue du profil quand le multilingue sera activé.
  return ref.watch(contentRepositoryProvider).fetchParcours(slug, lang: 'fr');
});

/// Micro-leçon d'un module (paramétré par l'id du module).
final lessonProvider = FutureProvider.autoDispose
    .family<LessonContent?, String>((ref, moduleId) async {
  return ref.watch(contentRepositoryProvider).fetchLesson(moduleId, lang: 'fr');
});
