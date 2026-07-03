// Modèles de contenu (lecture) exposés à l'UI, traductions déjà résolues.

class ProfessionInfo {
  const ProfessionInfo({required this.id, required this.slug, required this.name});
  final String id;
  final String slug;
  final String name;
}

class ModuleInfo {
  const ModuleInfo({
    required this.id,
    required this.slug,
    required this.title,
    required this.sortOrder,
  });
  final String id;
  final String slug;
  final String title;
  final int sortOrder;
}

class LevelWithModules {
  const LevelWithModules({
    required this.id,
    required this.code,
    required this.sortOrder,
    required this.modules,
  });
  final String id;

  /// 'debutant' | 'intermediaire' | 'avance'
  final String code;
  final int sortOrder;
  final List<ModuleInfo> modules;
}

/// Arbre d'un parcours métier : la profession + ses niveaux (avec leurs modules).
class Parcours {
  const Parcours({required this.profession, required this.levels});
  final ProfessionInfo profession;
  final List<LevelWithModules> levels;

  bool get isEmpty => levels.every((l) => l.modules.isEmpty);
}

/// Carte de micro-leçon (à swiper).
class LessonCard {
  const LessonCard({
    required this.order,
    required this.type,
    required this.content,
  });

  final int order;

  /// 'text' | 'analogy' | 'code' | 'image' | 'schema'
  final String type;
  final String content;
}

/// Micro-leçon d'un module : titre + cartes ordonnées.
class LessonContent {
  const LessonContent({
    required this.title,
    required this.durationMinutes,
    required this.cards,
  });

  final String title;
  final int durationMinutes;
  final List<LessonCard> cards;

  bool get isEmpty => cards.isEmpty;
}
