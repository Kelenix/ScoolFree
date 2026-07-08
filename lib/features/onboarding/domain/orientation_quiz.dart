// Quiz d'orientation (5-7 questions de centres d'intérêt) → recommandation de
// parcours métier.
//
// NOTE i18n : les libellés sont en français (langue maîtresse) directement ici,
// car ce sont des textes produit propres à l'onboarding. Ils seront déplacés
// vers le système de traduction (ARB / table `translations`) quand l'anglais
// sera activé (Phases 4-5). Le code de réponse (weights) reste stable.

/// Slugs des parcours réellement disponibles dans le MVP (seul le Front-End est
/// livré ; les autres arrivent en Phase 4). La recommandation est restreinte à
/// cette liste, mais le scoring est déjà générique pour tous les métiers.
// Métiers réellement disponibles (contenu importé en base). S'étend à mesure que
// les JSON des autres métiers sont fournis et intégrés au seed (Phase 4).
const List<String> kAvailableProfessionSlugs = [
  'developpeur-web-front-end',
  'developpeur-backend',
  'developpeur-mobile',
  'devops-cloud',
];

/// Parcours de repli si aucun score ne se dégage.
const String kFallbackProfessionSlug = 'developpeur-web-front-end';

class OrientationOption {
  const OrientationOption({
    required this.id,
    required this.label,
    this.weights = const {},
  });

  final String id;
  final String label;

  /// Poids par slug de profession (contribue au score de recommandation).
  final Map<String, int> weights;
}

class OrientationQuestion {
  const OrientationQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    this.multiSelect = false,
  });

  final String id;
  final String prompt;
  final List<OrientationOption> options;
  final bool multiSelect;
}

/// Les 6 questions d'orientation du MVP.
const List<OrientationQuestion> kOrientationQuestions = [
  OrientationQuestion(
    id: 'q_motivation',
    prompt: 'Qu\'est-ce qui t\'attire le plus dans l\'informatique ?',
    options: [
      OrientationOption(
        id: 'creer_interfaces',
        label: 'Créer des interfaces que les gens utilisent',
        weights: {'developpeur-web-front-end': 3, 'designer-ui-ux': 2},
      ),
      OrientationOption(
        id: 'analyser_donnees',
        label: 'Analyser des données et en tirer du sens',
        weights: {'data-analyst': 3},
      ),
      OrientationOption(
        id: 'proteger_systemes',
        label: 'Protéger les systèmes contre les attaques',
        weights: {'cybersecurite': 3},
      ),
      OrientationOption(
        id: 'construire_coulisses',
        label: 'Construire la logique en coulisses (serveurs, API)',
        weights: {'developpeur-backend': 3, 'devops-cloud': 1},
      ),
    ],
  ),
  OrientationQuestion(
    id: 'q_activite',
    prompt: 'Quelle activité te ressemble le plus ?',
    options: [
      OrientationOption(
        id: 'assembler_visuel',
        label: 'Assembler un rendu visuel pièce par pièce',
        weights: {'developpeur-web-front-end': 2, 'designer-ui-ux': 2},
      ),
      OrientationOption(
        id: 'resoudre_enigmes',
        label: 'Résoudre des énigmes logiques',
        weights: {'developpeur-backend': 2, 'cybersecurite': 2},
      ),
      OrientationOption(
        id: 'organiser_chiffres',
        label: 'Organiser et interpréter des chiffres',
        weights: {'data-analyst': 3},
      ),
      OrientationOption(
        id: 'automatiser',
        label: 'Automatiser des tâches répétitives',
        weights: {'devops-cloud': 3, 'developpeur-backend': 1},
      ),
    ],
  ),
  OrientationQuestion(
    id: 'q_outil',
    prompt: 'Avec quoi aimerais-tu passer tes journées ?',
    options: [
      OrientationOption(
        id: 'navigateur',
        label: 'Un navigateur web et du design',
        weights: {'developpeur-web-front-end': 3},
      ),
      OrientationOption(
        id: 'tableurs',
        label: 'Des tableurs et des graphiques',
        weights: {'data-analyst': 3},
      ),
      OrientationOption(
        id: 'terminal',
        label: 'Un terminal et des lignes de commande',
        weights: {'cybersecurite': 2, 'devops-cloud': 2, 'developpeur-backend': 1},
      ),
      OrientationOption(
        id: 'mobile',
        label: 'Une app mobile dans les mains',
        weights: {'developpeur-mobile': 3},
      ),
    ],
  ),
  OrientationQuestion(
    id: 'q_reussite',
    prompt: 'Une réussite qui te rendrait fier ?',
    options: [
      OrientationOption(
        id: 'site_ligne',
        label: 'Mettre un site en ligne, beau et fluide',
        weights: {'developpeur-web-front-end': 3},
      ),
      OrientationOption(
        id: 'prediction',
        label: 'Prédire une tendance à partir de données',
        weights: {'data-analyst': 3},
      ),
      OrientationOption(
        id: 'faille',
        label: 'Trouver une faille avant les pirates',
        weights: {'cybersecurite': 3},
      ),
      OrientationOption(
        id: 'equipe',
        label: 'Coordonner une équipe jusqu\'à la livraison',
        weights: {'chef-projet-it': 3},
      ),
    ],
  ),
  OrientationQuestion(
    id: 'q_style',
    prompt: 'Ton style de travail ?',
    options: [
      OrientationOption(
        id: 'detail_visuel',
        label: 'Souci du détail visuel',
        weights: {'developpeur-web-front-end': 2, 'designer-ui-ux': 2},
      ),
      OrientationOption(
        id: 'rigueur',
        label: 'Rigueur et méthode',
        weights: {'cybersecurite': 2, 'developpeur-backend': 2},
      ),
      OrientationOption(
        id: 'curiosite_chiffres',
        label: 'Curiosité pour les chiffres',
        weights: {'data-analyst': 2},
      ),
      OrientationOption(
        id: 'vision_ensemble',
        label: 'Vision d\'ensemble et coordination',
        weights: {'chef-projet-it': 2, 'devops-cloud': 1},
      ),
    ],
  ),
  OrientationQuestion(
    id: 'q_premier_pas',
    prompt: 'Par quoi aimerais-tu commencer ?',
    options: [
      OrientationOption(
        id: 'html_css',
        label: 'Donner forme à une page (HTML/CSS)',
        weights: {'developpeur-web-front-end': 3},
      ),
      OrientationOption(
        id: 'sql',
        label: 'Interroger une base de données',
        weights: {'data-analyst': 2, 'developpeur-backend': 2},
      ),
      OrientationOption(
        id: 'reseau',
        label: 'Comprendre les réseaux et le web',
        weights: {'cybersecurite': 3},
      ),
      OrientationOption(
        id: 'app',
        label: 'Coder une petite application',
        weights: {'developpeur-mobile': 2, 'developpeur-backend': 1},
      ),
    ],
  ),
  OrientationQuestion(
    id: 'q_face_probleme',
    prompt: 'Face à un problème, ton réflexe c\'est de...',
    options: [
      OrientationOption(
        id: 'tester_visuellement',
        label: 'Tester visuellement jusqu\'à ce que ça marche',
        weights: {'developpeur-web-front-end': 2, 'designer-ui-ux': 1},
      ),
      OrientationOption(
        id: 'chercher_donnees',
        label: 'Chercher la réponse dans les données',
        weights: {'data-analyst': 3},
      ),
      OrientationOption(
        id: 'demonter_mecanisme',
        label: 'Démonter le mécanisme pour comprendre',
        weights: {'cybersecurite': 2, 'developpeur-backend': 2},
      ),
      OrientationOption(
        id: 'planifier_etapes',
        label: 'Planifier les étapes et répartir le travail',
        weights: {'chef-projet-it': 3, 'devops-cloud': 1},
      ),
    ],
  ),
];

/// Calcule le parcours recommandé à partir des identifiants d'options choisies.
///
/// Additionne les poids par profession, puis retourne la profession la mieux
/// classée **parmi celles disponibles** ([kAvailableProfessionSlugs]). En cas
/// d'égalité ou d'absence de signal, renvoie [kFallbackProfessionSlug].
String recommendProfession(Set<String> selectedOptionIds) {
  final scores = <String, int>{};
  for (final question in kOrientationQuestions) {
    for (final option in question.options) {
      if (!selectedOptionIds.contains(option.id)) continue;
      option.weights.forEach((slug, w) {
        scores[slug] = (scores[slug] ?? 0) + w;
      });
    }
  }

  String? best;
  var bestScore = -1;
  for (final slug in kAvailableProfessionSlugs) {
    final score = scores[slug] ?? 0;
    if (score > bestScore) {
      bestScore = score;
      best = slug;
    }
  }
  return best ?? kFallbackProfessionSlug;
}
