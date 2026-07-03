-- =============================================================================
-- ScoolFree — Migration 0003 : contenu pédagogique (Approche B multilingue)
--
-- Principe : chaque entité a une table « maître » (données neutres/structure +
-- code non traduisible) et une table de traduction associée filtrée par `lang`,
-- avec fallback applicatif vers le français. JAMAIS de colonne par langue.
--
-- Sécurité :
--   * RLS activée sur TOUTES les tables (aucune sans policy).
--   * Contenu lisible par les utilisateurs authentifiés.
--   * Colonnes « solution » (bonnes réponses, ordre correct, explications) NON
--     lisibles par le client : REVOKE au niveau colonne. La correction se fera
--     via une RPC `check_answer` (SECURITY DEFINER) en Phase 1 (anti-triche,
--     exigence INTAKE §Sécurité + 1.6).
-- =============================================================================

-- =============================================================================
-- 1. PROFESSIONS (métiers)
-- =============================================================================
create table if not exists public.professions (
  id          uuid primary key default gen_random_uuid(),
  slug        text unique not null,          -- ex. 'developpeur-web-front-end'
  icon        text,
  color       text,
  sort_order  smallint not null default 0,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
drop trigger if exists trg_professions_updated_at on public.professions;
create trigger trg_professions_updated_at before update on public.professions
  for each row execute function public.set_updated_at();

create table if not exists public.profession_translations (
  id            uuid primary key default gen_random_uuid(),
  profession_id uuid not null references public.professions (id) on delete cascade,
  lang          text not null check (lang in ('fr', 'en', 'es', 'it')),
  name          text not null,
  tagline       text,
  unique (profession_id, lang)
);
create index if not exists idx_profession_tr_profession on public.profession_translations (profession_id);

-- FK différée depuis users (créée maintenant que professions existe).
alter table public.users
  drop constraint if exists users_recommended_profession_fk;
alter table public.users
  add constraint users_recommended_profession_fk
  foreign key (recommended_profession_id)
  references public.professions (id) on delete set null;

-- =============================================================================
-- 2. LEVELS (niveaux : débutant / intermédiaire / avancé, par métier)
-- Libellés traduits côté UI (ARB) : pas de table de traduction dédiée.
-- =============================================================================
create table if not exists public.levels (
  id            uuid primary key default gen_random_uuid(),
  profession_id uuid not null references public.professions (id) on delete cascade,
  code          text not null check (code in ('debutant', 'intermediaire', 'avance')),
  sort_order    smallint not null default 0,
  created_at    timestamptz not null default now(),
  unique (profession_id, code)
);
create index if not exists idx_levels_profession on public.levels (profession_id);

-- =============================================================================
-- 3. MODULES (un fichier JSON source = un module)
-- =============================================================================
create table if not exists public.modules (
  id                 uuid primary key default gen_random_uuid(),
  level_id           uuid not null references public.levels (id) on delete cascade,
  slug               text not null,               -- ex. '01-html-structure-base'
  sort_order         smallint not null default 0,
  estimated_minutes  smallint not null default 3,
  source_file        text,                        -- traçabilité vers le JSON importé
  is_active          boolean not null default true,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  unique (level_id, slug)
);
create index if not exists idx_modules_level on public.modules (level_id);
drop trigger if exists trg_modules_updated_at on public.modules;
create trigger trg_modules_updated_at before update on public.modules
  for each row execute function public.set_updated_at();

create table if not exists public.module_translations (
  id         uuid primary key default gen_random_uuid(),
  module_id  uuid not null references public.modules (id) on delete cascade,
  lang       text not null check (lang in ('fr', 'en', 'es', 'it')),
  title      text not null,
  unique (module_id, lang)
);
create index if not exists idx_module_tr_module on public.module_translations (module_id);

-- =============================================================================
-- 4. LESSONS + cartes (micro-leçon à swiper)
-- =============================================================================
create table if not exists public.lessons (
  id                        uuid primary key default gen_random_uuid(),
  module_id                 uuid not null references public.modules (id) on delete cascade,
  duration_estimate_minutes smallint not null default 3,
  sort_order                smallint not null default 0,
  created_at                timestamptz not null default now(),
  updated_at                timestamptz not null default now()
);
create index if not exists idx_lessons_module on public.lessons (module_id);
drop trigger if exists trg_lessons_updated_at on public.lessons;
create trigger trg_lessons_updated_at before update on public.lessons
  for each row execute function public.set_updated_at();

create table if not exists public.lesson_translations (
  id         uuid primary key default gen_random_uuid(),
  lesson_id  uuid not null references public.lessons (id) on delete cascade,
  lang       text not null check (lang in ('fr', 'en', 'es', 'it')),
  title      text not null,
  unique (lesson_id, lang)
);
create index if not exists idx_lesson_tr_lesson on public.lesson_translations (lesson_id);

create table if not exists public.lesson_cards (
  id          uuid primary key default gen_random_uuid(),
  lesson_id   uuid not null references public.lessons (id) on delete cascade,
  card_order  smallint not null,
  type        text not null check (type in ('text', 'analogy', 'code', 'image', 'schema')),
  created_at  timestamptz not null default now(),
  unique (lesson_id, card_order)
);
create index if not exists idx_lesson_cards_lesson on public.lesson_cards (lesson_id);

create table if not exists public.lesson_card_translations (
  id       uuid primary key default gen_random_uuid(),
  card_id  uuid not null references public.lesson_cards (id) on delete cascade,
  lang     text not null check (lang in ('fr', 'en', 'es', 'it')),
  content  text not null,
  unique (card_id, lang)
);
create index if not exists idx_lesson_card_tr_card on public.lesson_card_translations (card_id);

-- =============================================================================
-- 5. QUESTIONS + traductions + choix + paires (7 formats)
-- =============================================================================
create table if not exists public.questions (
  id             uuid primary key default gen_random_uuid(),
  module_id      uuid not null references public.modules (id) on delete cascade,
  external_ref   text unique,   -- id_temp du JSON (idempotence des imports)
  format         text not null check (format in
                    ('qcm', 'vrai_faux', 'fill_blank', 'bug_hunting',
                     'match_pairs', 'spot_output', 'drag_drop')),
  difficulty     text not null default 'facile'
                    check (difficulty in ('facile', 'moyen', 'difficile')),
  code_snippet   text,          -- CODE : non traduit, reste identique (INTAKE)
  concept_tested text,
  sort_order     smallint not null default 0,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index if not exists idx_questions_module on public.questions (module_id);
drop trigger if exists trg_questions_updated_at on public.questions;
create trigger trg_questions_updated_at before update on public.questions
  for each row execute function public.set_updated_at();

create table if not exists public.question_translations (
  id                         uuid primary key default gen_random_uuid(),
  question_id                uuid not null references public.questions (id) on delete cascade,
  lang                       text not null check (lang in ('fr', 'en', 'es', 'it')),
  question_text              text not null,
  correct_answer_explanation text not null,   -- SENSIBLE (révèle la réponse)
  memory_tip                 text,
  unique (question_id, lang)
);
create index if not exists idx_question_tr_question on public.question_translations (question_id);

-- Choix (qcm, vrai_faux, fill_blank, spot_output) + lignes (drag_drop).
create table if not exists public.question_choices (
  id             uuid primary key default gen_random_uuid(),
  question_id    uuid not null references public.questions (id) on delete cascade,
  choice_key     text not null,          -- 'a','b','c'... (référence stable)
  content_code   text,                   -- contenu NON traduit (ligne de code pour drag_drop)
  is_correct     boolean not null default false,  -- SENSIBLE
  correct_order  smallint,               -- SENSIBLE (position correcte, drag_drop)
  sort_order     smallint not null default 0,
  unique (question_id, choice_key)
);
create index if not exists idx_question_choices_question on public.question_choices (question_id);

create table if not exists public.question_choice_translations (
  id           uuid primary key default gen_random_uuid(),
  choice_id    uuid not null references public.question_choices (id) on delete cascade,
  lang         text not null check (lang in ('fr', 'en', 'es', 'it')),
  content      text,                     -- texte de réponse traduit
  explanation  text,                     -- SENSIBLE (explication de mauvaise réponse)
  unique (choice_id, lang)
);
create index if not exists idx_question_choice_tr_choice on public.question_choice_translations (choice_id);

-- Paires (match_pairs) : left = terme/code (non traduit), right = définition (traduite).
-- L'appariement correct (left <-> right de même pair_order) est SENSIBLE.
create table if not exists public.question_pairs (
  id          uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.questions (id) on delete cascade,
  pair_order  smallint not null,
  left_code   text not null,             -- terme/code affiché à gauche
  unique (question_id, pair_order)
);
create index if not exists idx_question_pairs_question on public.question_pairs (question_id);

create table if not exists public.question_pair_translations (
  id         uuid primary key default gen_random_uuid(),
  pair_id    uuid not null references public.question_pairs (id) on delete cascade,
  lang       text not null check (lang in ('fr', 'en', 'es', 'it')),
  right_text text not null,              -- définition/valeur à associer (traduite)
  unique (pair_id, lang)
);
create index if not exists idx_question_pair_tr_pair on public.question_pair_translations (pair_id);

-- =============================================================================
-- 6. GLOSSAIRE
-- =============================================================================
create table if not exists public.glossary (
  id          uuid primary key default gen_random_uuid(),
  term_key    text unique not null,      -- clé canonique, ex. 'html'
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
drop trigger if exists trg_glossary_updated_at on public.glossary;
create trigger trg_glossary_updated_at before update on public.glossary
  for each row execute function public.set_updated_at();

create table if not exists public.glossary_translations (
  id               uuid primary key default gen_random_uuid(),
  glossary_id      uuid not null references public.glossary (id) on delete cascade,
  lang             text not null check (lang in ('fr', 'en', 'es', 'it')),
  term             text not null,
  short_definition text not null,
  concrete_example text,
  unique (glossary_id, lang)
);
create index if not exists idx_glossary_tr_glossary on public.glossary_translations (glossary_id);
