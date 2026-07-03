# Modèle de données — ScoolFree

> Schéma Postgres/Supabase. Multilingue **Approche B** : une table « maître »
> (structure + code non traduit) + une table `*_translations` filtrée par `lang`,
> fallback applicatif vers le français. Défini dans `supabase/migrations/`.

## Diagramme (contenu + utilisateur)

```mermaid
erDiagram
    professions ||--o{ profession_translations : traduit
    professions ||--o{ levels : contient
    levels ||--o{ modules : contient
    modules ||--o{ module_translations : traduit
    modules ||--|| lessons : possede
    lessons ||--o{ lesson_translations : traduit
    lessons ||--o{ lesson_cards : contient
    lesson_cards ||--o{ lesson_card_translations : traduit
    modules ||--o{ questions : contient
    questions ||--o{ question_translations : traduit
    questions ||--o{ question_choices : propose
    question_choices ||--o{ question_choice_translations : traduit
    questions ||--o{ question_pairs : appariement
    question_pairs ||--o{ question_pair_translations : traduit
    glossary ||--o{ glossary_translations : traduit
    professions ||--o{ users : recommande
    auth_users ||--|| users : profil
```

## Tables

### Utilisateur
- **users** — profil 1:1 avec `auth.users`. Champs : `display_name`, `avatar_url`,
  `ui_language`, `daily_goal_minutes` (5/10/15), `starting_level_code`,
  `recommended_profession_id`, `is_premium` (préparé MVP), `onboarding_completed`.
  RLS : lecture/écriture de **sa propre** ligne uniquement.

### Contenu (maître + traductions)
- **professions** / **profession_translations** — métiers. Slug stable, nom traduit.
- **levels** — `debutant`/`intermediaire`/`avance` par métier (libellés via ARB UI).
- **modules** / **module_translations** — un fichier JSON source = un module.
- **lessons** / **lesson_translations** — micro-leçon.
- **lesson_cards** / **lesson_card_translations** — cartes à swiper (`text`,`analogy`,…).
- **questions** / **question_translations** — 7 formats ; `code_snippet` non traduit,
  `question_text` / `correct_answer_explanation` / `memory_tip` traduits.
- **question_choices** / **question_choice_translations** — choix (QCM, V/F, fill,
  spot_output, bug_hunting) et lignes de code (drag_drop, dans `content_code`).
- **question_pairs** / **question_pair_translations** — associations (match_pairs).
- **glossary** / **glossary_translations** — termes techniques cliquables.

## Colonnes « solution » (sécurité anti-triche)

| Colonne | Table | Exposition client |
|---------|-------|-------------------|
| `is_correct`, `correct_order` | question_choices | **masquée** (GRANT colonne) |
| `correct_answer_explanation` | question_translations | **masquée** |
| `explanation` (mauvaise réponse) | question_choice_translations | **masquée** |
| mapping left↔right | question_pairs / *_translations | **non lisible** (aucune policy client) |

Ces données ne seront servies qu'après réponse, via la RPC `check_answer`
(SECURITY DEFINER, Phase 1). Voir `DECISION_LOG.md` ADR-003.

## Conventions

- PK `uuid` (`gen_random_uuid`) ; en seed, UUID **déterministes** (idempotence).
- `created_at` / `updated_at` (trigger `set_updated_at`).
- Index sur toutes les FK et les couples `(entité_id, lang)`.
- Unicité : `slug`, `external_ref` (id_temp JSON), `(x_id, lang)`.

## Traçabilité contenu

Chaque module conserve `source_file` (chemin du JSON d'origine) et chaque question
son `external_ref` (`id_temp`), garantissant un ré-import idempotent et l'audit.
