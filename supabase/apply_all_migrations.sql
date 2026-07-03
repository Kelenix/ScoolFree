-- ScoolFree — migrations 0001 -> 0009 (ré-exécutable). Puis seed parts 01->07.

-- >>> supabase/migrations/0001_extensions_and_functions.sql <<<

-- =============================================================================
-- ScoolFree — Migration 0001 : extensions & fonctions utilitaires
-- Idempotente et rejouable. Base de toutes les migrations suivantes.
-- =============================================================================

-- UUID (gen_random_uuid est fourni par pgcrypto / natif Postgres >= 13).
create extension if not exists "pgcrypto";

-- -----------------------------------------------------------------------------
-- Fonction : maintient automatiquement la colonne updated_at à jour.
-- -----------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- -----------------------------------------------------------------------------
-- Fonction : crée automatiquement le profil public.users à l'inscription.
-- Déclenchée par un trigger sur auth.users (voir migration 0002).
-- SECURITY DEFINER car elle écrit dans public.users depuis le contexte auth.
-- -----------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  -- display_name robuste : full_name > partie locale de l'email > '' (comptes
  -- anonymes sans email → jamais NULL, la colonne est NOT NULL).
  insert into public.users (id, display_name, avatar_url)
  values (
    new.id,
    coalesce(
      nullif(new.raw_user_meta_data ->> 'full_name', ''),
      nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
      ''
    ),
    new.raw_user_meta_data ->> 'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- >>> supabase/migrations/0002_users.sql <<<

-- =============================================================================
-- ScoolFree — Migration 0002 : profil utilisateur étendu
-- Lié 1:1 à auth.users. RLS activée : chacun n'accède qu'à SON profil.
-- =============================================================================

create table if not exists public.users (
  id                        uuid primary key references auth.users (id) on delete cascade,
  display_name              text        not null default '',
  avatar_url                text,
  ui_language               text        not null default 'fr'
                              check (ui_language in ('fr', 'en', 'es', 'it')),
  daily_goal_minutes        smallint    not null default 10
                              check (daily_goal_minutes in (5, 10, 15)),
  starting_level_code       text        check (starting_level_code in ('debutant', 'intermediaire', 'avance')),
  recommended_profession_id uuid,       -- FK ajoutée en 0003 (après création de professions)
  is_premium                boolean     not null default false,
  onboarding_completed      boolean     not null default false,
  created_at                timestamptz not null default now(),
  updated_at                timestamptz not null default now()
);

comment on table public.users is
  'Profil applicatif étendu, lié 1:1 à auth.users. is_premium préparé dès le MVP (Phase 1).';

drop trigger if exists trg_users_updated_at on public.users;
create trigger trg_users_updated_at
  before update on public.users
  for each row execute function public.set_updated_at();

-- Création automatique du profil à l'inscription (email, Google, etc.).
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- -----------------------------------------------------------------------------
-- RLS : un utilisateur ne voit et ne modifie que sa propre ligne.
-- -----------------------------------------------------------------------------
alter table public.users enable row level security;

drop policy if exists "users_select_own" on public.users;
create policy "users_select_own"
  on public.users for select
  using (auth.uid() = id);

drop policy if exists "users_update_own" on public.users;
create policy "users_update_own"
  on public.users for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "users_insert_own" on public.users;
create policy "users_insert_own"
  on public.users for insert
  with check (auth.uid() = id);

-- Note : pas de policy DELETE côté client. La suppression de compte (RGPD,
-- exigence 1.11) passera par une Edge Function `delete_account` (SECURITY DEFINER)
-- en Phase 1, qui supprime auth.users → cascade sur public.users.

-- >>> supabase/migrations/0003_content.sql <<<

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

-- >>> supabase/migrations/0004_rls_content.sql <<<

-- =============================================================================
-- ScoolFree — Migration 0004 : RLS & sécurité colonne du contenu
--
-- Règles :
--   * RLS activée sur TOUTES les tables de contenu (point n°1 : aucune sans policy).
--   * Le contenu publié est lisible par les utilisateurs authentifiés (lecture seule).
--   * Les écritures se font uniquement via le rôle service_role (script d'import),
--     qui contourne la RLS — donc pas de policy insert/update/delete côté client.
--   * Les colonnes « solution » sont masquées au client par des GRANT de colonnes
--     ciblés (table-level SELECT révoqué au préalable pour que le grain colonne
--     s'applique réellement). Elles ne seront servies qu'après validation via la
--     RPC `check_answer` (Phase 1).
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Helper local : active la RLS + une policy SELECT (authenticated) + le GRANT
-- SELECT complet, pour les tables entièrement publiques (sans colonne sensible).
-- -----------------------------------------------------------------------------
do $$
declare
  t text;
  public_tables text[] := array[
    'professions', 'profession_translations',
    'levels',
    'modules', 'module_translations',
    'lessons', 'lesson_translations',
    'lesson_cards', 'lesson_card_translations',
    'questions',
    'glossary', 'glossary_translations'
  ];
begin
  foreach t in array public_tables loop
    execute format('alter table public.%I enable row level security;', t);
    execute format('drop policy if exists "%s_read" on public.%I;', t, t);
    execute format(
      'create policy "%s_read" on public.%I for select to authenticated using (true);',
      t, t);
    -- GRANT explicite (robuste quels que soient les default privileges).
    execute format('grant select on public.%I to authenticated;', t);
  end loop;
end;
$$;

-- =============================================================================
-- Tables à colonnes sensibles : RLS + policy + GRANT de colonnes sûres seulement.
-- =============================================================================

-- --- question_translations : masque correct_answer_explanation ---------------
alter table public.question_translations enable row level security;
drop policy if exists "question_translations_read" on public.question_translations;
create policy "question_translations_read"
  on public.question_translations for select to authenticated using (true);
revoke select on public.question_translations from anon, authenticated;
grant select (id, question_id, lang, question_text, memory_tip)
  on public.question_translations to authenticated;

-- --- question_choices : masque is_correct et correct_order --------------------
alter table public.question_choices enable row level security;
drop policy if exists "question_choices_read" on public.question_choices;
create policy "question_choices_read"
  on public.question_choices for select to authenticated using (true);
revoke select on public.question_choices from anon, authenticated;
grant select (id, question_id, choice_key, content_code, sort_order)
  on public.question_choices to authenticated;

-- --- question_choice_translations : masque explanation (mauvaise réponse) -----
alter table public.question_choice_translations enable row level security;
drop policy if exists "question_choice_translations_read" on public.question_choice_translations;
create policy "question_choice_translations_read"
  on public.question_choice_translations for select to authenticated using (true);
revoke select on public.question_choice_translations from anon, authenticated;
grant select (id, choice_id, lang, content)
  on public.question_choice_translations to authenticated;

-- =============================================================================
-- Tables d'appariement (match_pairs) : RLS activée mais AUCUNE policy client.
-- La corrélation left <-> right est la solution ; elle ne sera exposée
-- (mélangée) que via une RPC dédiée en Phase 1. Défaut = deny pour le client.
-- =============================================================================
alter table public.question_pairs enable row level security;
alter table public.question_pair_translations enable row level security;
revoke select on public.question_pairs from anon, authenticated;
revoke select on public.question_pair_translations from anon, authenticated;

-- >>> supabase/migrations/0005_anon_read_content.sql <<<

-- =============================================================================
-- ScoolFree — Migration 0005 : lecture du contenu par le rôle `anon`
--
-- Contexte : le contenu pédagogique (catalogue) est destiné à être consultable,
-- y compris avant connexion. On étend au rôle `anon` la MÊME lecture que
-- `authenticated`, en conservant EXACTEMENT les mêmes protections anti-triche :
--   * colonnes « solution » toujours masquées (grants de colonnes ciblés) ;
--   * tables d'appariement (question_pairs*) toujours non lisibles côté client.
-- Ré-exécutable (drop policy if exists). Voir DECISION_LOG ADR-006.
-- =============================================================================

-- Tables entièrement publiques : policy SELECT `anon` + GRANT complet.
do $$
declare
  t text;
  public_tables text[] := array[
    'professions', 'profession_translations',
    'levels',
    'modules', 'module_translations',
    'lessons', 'lesson_translations',
    'lesson_cards', 'lesson_card_translations',
    'questions',
    'glossary', 'glossary_translations'
  ];
begin
  foreach t in array public_tables loop
    execute format('drop policy if exists "%s_read_anon" on public.%I;', t, t);
    execute format(
      'create policy "%s_read_anon" on public.%I for select to anon using (true);',
      t, t);
    execute format('grant select on public.%I to anon;', t);
  end loop;
end;
$$;

-- Tables à colonnes sensibles : policy `anon` + GRANT des colonnes SÛRES seulement
-- (les colonnes solution restent non accordées à anon).

drop policy if exists "question_translations_read_anon" on public.question_translations;
create policy "question_translations_read_anon"
  on public.question_translations for select to anon using (true);
grant select (id, question_id, lang, question_text, memory_tip)
  on public.question_translations to anon;

drop policy if exists "question_choices_read_anon" on public.question_choices;
create policy "question_choices_read_anon"
  on public.question_choices for select to anon using (true);
grant select (id, question_id, choice_key, content_code, sort_order)
  on public.question_choices to anon;

drop policy if exists "question_choice_translations_read_anon" on public.question_choice_translations;
create policy "question_choice_translations_read_anon"
  on public.question_choice_translations for select to anon using (true);
grant select (id, choice_id, lang, content)
  on public.question_choice_translations to anon;

-- question_pairs / question_pair_translations : AUCUNE lecture client (ni anon
-- ni authenticated) — l'appariement correct reste la solution, servie par RPC
-- ultérieurement. On ne change rien ici (défaut = deny).

-- >>> supabase/migrations/0006_quiz_rpc.sql <<<

-- =============================================================================
-- ScoolFree — Migration 0006 : RPC du moteur de quiz (anti-triche)
--
-- Deux fonctions SECURITY DEFINER :
--   * get_module_quiz : renvoie les questions d'un module SANS les solutions
--     (is_correct, correct_order, appariements, explications), choix mélangés.
--   * check_answer : valide une réponse CÔTÉ SERVEUR et renvoie le verdict +
--     l'explication. La bonne réponse ne quitte jamais le serveur avant validation.
-- Ré-exécutable (create or replace).
-- =============================================================================

-- -----------------------------------------------------------------------------
-- get_module_quiz : liste des questions à afficher (sans solution).
-- volatile (utilise random() pour mélanger les choix).
-- -----------------------------------------------------------------------------
create or replace function public.get_module_quiz(
  p_module_id uuid,
  p_lang text default 'fr'
)
returns jsonb
language sql
security definer
set search_path = public
as $$
  select coalesce(jsonb_agg(item order by q_sort), '[]'::jsonb)
  from (
    select
      qu.sort_order as q_sort,
      jsonb_build_object(
        'id', qu.id,
        'format', qu.format,
        'difficulty', qu.difficulty,
        'code_snippet', qu.code_snippet,
        'question_text', coalesce(qt.question_text, qtf.question_text),
        'options',
          case when qu.format in
            ('qcm','vrai_faux','fill_blank','spot_output','bug_hunting','drag_drop')
          then (
            select jsonb_agg(
              jsonb_build_object(
                'key', c.choice_key,
                'content', coalesce(ct.content, ctf.content, c.content_code)
              ) order by random()
            )
            from question_choices c
            left join question_choice_translations ct
              on ct.choice_id = c.id and ct.lang = p_lang
            left join question_choice_translations ctf
              on ctf.choice_id = c.id and ctf.lang = 'fr'
            where c.question_id = qu.id
          ) else null end,
        'lefts',
          case when qu.format = 'match_pairs'
          then (
            select jsonb_agg(p.left_code order by random())
            from question_pairs p where p.question_id = qu.id
          ) else null end,
        'rights',
          case when qu.format = 'match_pairs'
          then (
            select jsonb_agg(coalesce(pt.right_text, ptf.right_text) order by random())
            from question_pairs p
            left join question_pair_translations pt
              on pt.pair_id = p.id and pt.lang = p_lang
            left join question_pair_translations ptf
              on ptf.pair_id = p.id and ptf.lang = 'fr'
            where p.question_id = qu.id
          ) else null end
      ) as item
    from questions qu
    left join question_translations qt
      on qt.question_id = qu.id and qt.lang = p_lang
    left join question_translations qtf
      on qtf.question_id = qu.id and qtf.lang = 'fr'
    where qu.module_id = p_module_id
  ) sub;
$$;

-- -----------------------------------------------------------------------------
-- check_answer : validation serveur d'une réponse.
--   p_answer (jsonb) selon le format :
--     choix  : {"key":"b"}
--     drag   : {"order":["e","b","c","d","a"]}   (choice_key dans l'ordre choisi)
--     pairs  : {"pairs":[{"left":"<code>","right":"<texte>"}, ...]}
-- Retour : { correct, correct_answer, explanation, memory_tip, wrong_explanation }
-- -----------------------------------------------------------------------------
create or replace function public.check_answer(
  p_question_id uuid,
  p_answer jsonb,
  p_lang text default 'fr'
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_format text;
  v_correct boolean := false;
  v_explanation text;
  v_memory_tip text;
  v_correct_answer jsonb;
  v_wrong_expl text;
begin
  select format into v_format from questions where id = p_question_id;
  if v_format is null then
    raise exception 'Question introuvable';
  end if;

  select coalesce(qt.correct_answer_explanation, qtf.correct_answer_explanation),
         coalesce(qt.memory_tip, qtf.memory_tip)
    into v_explanation, v_memory_tip
  from questions qu
  left join question_translations qt on qt.question_id = qu.id and qt.lang = p_lang
  left join question_translations qtf on qtf.question_id = qu.id and qtf.lang = 'fr'
  where qu.id = p_question_id;

  if v_format in ('qcm','vrai_faux','fill_blank','spot_output','bug_hunting') then
    select coalesce(bool_or(is_correct), false) into v_correct
    from question_choices
    where question_id = p_question_id and choice_key = (p_answer ->> 'key');

    select jsonb_agg(choice_key) into v_correct_answer
    from question_choices where question_id = p_question_id and is_correct;

    select coalesce(ct.explanation, ctf.explanation) into v_wrong_expl
    from question_choices c
    left join question_choice_translations ct on ct.choice_id = c.id and ct.lang = p_lang
    left join question_choice_translations ctf on ctf.choice_id = c.id and ctf.lang = 'fr'
    where c.question_id = p_question_id
      and c.choice_key = (p_answer ->> 'key') and not c.is_correct;

  elsif v_format = 'drag_drop' then
    select coalesce(bool_and(c.correct_order = ord.idx - 1), false) into v_correct
    from jsonb_array_elements_text(p_answer -> 'order')
         with ordinality as ord(key, idx)
    join question_choices c
      on c.question_id = p_question_id and c.choice_key = ord.key;

    select jsonb_agg(choice_key order by correct_order) into v_correct_answer
    from question_choices
    where question_id = p_question_id and correct_order is not null;

  elsif v_format = 'match_pairs' then
    select coalesce(bool_and(matched), false) into v_correct
    from (
      select exists(
        select 1 from question_pairs p
        left join question_pair_translations pt on pt.pair_id = p.id and pt.lang = p_lang
        left join question_pair_translations ptf on ptf.pair_id = p.id and ptf.lang = 'fr'
        where p.question_id = p_question_id
          and p.left_code = elem ->> 'left'
          and coalesce(pt.right_text, ptf.right_text) = elem ->> 'right'
      ) as matched
      from jsonb_array_elements(p_answer -> 'pairs') as elem
    ) checks;

    select jsonb_agg(
      jsonb_build_object('left', p.left_code,
                         'right', coalesce(pt.right_text, ptf.right_text))
      order by p.pair_order
    ) into v_correct_answer
    from question_pairs p
    left join question_pair_translations pt on pt.pair_id = p.id and pt.lang = p_lang
    left join question_pair_translations ptf on ptf.pair_id = p.id and ptf.lang = 'fr'
    where p.question_id = p_question_id;
  end if;

  return jsonb_build_object(
    'correct', v_correct,
    'correct_answer', v_correct_answer,
    'explanation', v_explanation,
    'memory_tip', v_memory_tip,
    'wrong_explanation', v_wrong_expl
  );
end;
$$;

grant execute on function public.get_module_quiz(uuid, text) to anon, authenticated;
grant execute on function public.check_answer(uuid, jsonb, text) to anon, authenticated;

-- >>> supabase/migrations/0007_review_rpc.sql <<<

-- =============================================================================
-- ScoolFree — Migration 0007 : RPC de révision (répétition espacée)
--
-- get_questions : renvoie un lot de questions (par ids) SANS les solutions,
-- même structure que get_module_quiz. Sert aux sessions de révision qui
-- piochent des questions à travers plusieurs modules. Ré-exécutable.
-- =============================================================================

create or replace function public.get_questions(
  p_ids uuid[],
  p_lang text default 'fr'
)
returns jsonb
language sql
security definer
set search_path = public
as $$
  select coalesce(jsonb_agg(item order by q_sort), '[]'::jsonb)
  from (
    select
      qu.sort_order as q_sort,
      jsonb_build_object(
        'id', qu.id,
        'format', qu.format,
        'difficulty', qu.difficulty,
        'code_snippet', qu.code_snippet,
        'question_text', coalesce(qt.question_text, qtf.question_text),
        'options',
          case when qu.format in
            ('qcm','vrai_faux','fill_blank','spot_output','bug_hunting','drag_drop')
          then (
            select jsonb_agg(
              jsonb_build_object(
                'key', c.choice_key,
                'content', coalesce(ct.content, ctf.content, c.content_code)
              ) order by random()
            )
            from question_choices c
            left join question_choice_translations ct
              on ct.choice_id = c.id and ct.lang = p_lang
            left join question_choice_translations ctf
              on ctf.choice_id = c.id and ctf.lang = 'fr'
            where c.question_id = qu.id
          ) else null end,
        'lefts',
          case when qu.format = 'match_pairs'
          then (
            select jsonb_agg(p.left_code order by random())
            from question_pairs p where p.question_id = qu.id
          ) else null end,
        'rights',
          case when qu.format = 'match_pairs'
          then (
            select jsonb_agg(coalesce(pt.right_text, ptf.right_text) order by random())
            from question_pairs p
            left join question_pair_translations pt
              on pt.pair_id = p.id and pt.lang = p_lang
            left join question_pair_translations ptf
              on ptf.pair_id = p.id and ptf.lang = 'fr'
            where p.question_id = qu.id
          ) else null end
      ) as item
    from questions qu
    left join question_translations qt
      on qt.question_id = qu.id and qt.lang = p_lang
    left join question_translations qtf
      on qtf.question_id = qu.id and qtf.lang = 'fr'
    where qu.id = any(p_ids)
  ) sub;
$$;

grant execute on function public.get_questions(uuid[], text) to anon, authenticated;

-- >>> supabase/migrations/0008_challenge_rpc.sql <<<

-- =============================================================================
-- ScoolFree — Migration 0008 : RPC des défis hebdomadaires (Phase 2.5)
--
-- get_challenge_questions : renvoie un lot déterministe de questions (par métier)
-- SANS les solutions, pour le défi de la semaine. L'ordre pseudo-aléatoire est
-- stable pour un `p_seed` donné (numéro de semaine) → même défi toute la semaine.
-- Ré-exécutable.
-- =============================================================================

create or replace function public.get_challenge_questions(
  p_profession_slug text,
  p_seed integer,
  p_count integer default 20,
  p_lang text default 'fr'
)
returns jsonb
language sql
security definer
set search_path = public
as $$
  select coalesce(jsonb_agg(item), '[]'::jsonb)
  from (
    select
      jsonb_build_object(
        'id', qu.id,
        'format', qu.format,
        'difficulty', qu.difficulty,
        'code_snippet', qu.code_snippet,
        'question_text', coalesce(qt.question_text, qtf.question_text),
        'options',
          case when qu.format in
            ('qcm','vrai_faux','fill_blank','spot_output','bug_hunting','drag_drop')
          then (
            select jsonb_agg(
              jsonb_build_object(
                'key', c.choice_key,
                'content', coalesce(ct.content, ctf.content, c.content_code)
              ) order by random()
            )
            from question_choices c
            left join question_choice_translations ct
              on ct.choice_id = c.id and ct.lang = p_lang
            left join question_choice_translations ctf
              on ctf.choice_id = c.id and ctf.lang = 'fr'
            where c.question_id = qu.id
          ) else null end,
        'lefts',
          case when qu.format = 'match_pairs'
          then (
            select jsonb_agg(p.left_code order by random())
            from question_pairs p where p.question_id = qu.id
          ) else null end,
        'rights',
          case when qu.format = 'match_pairs'
          then (
            select jsonb_agg(coalesce(pt.right_text, ptf.right_text) order by random())
            from question_pairs p
            left join question_pair_translations pt
              on pt.pair_id = p.id and pt.lang = p_lang
            left join question_pair_translations ptf
              on ptf.pair_id = p.id and ptf.lang = 'fr'
            where p.question_id = qu.id
          ) else null end
      ) as item
    from questions qu
    join modules m on m.id = qu.module_id
    join levels l on l.id = m.level_id
    join professions p on p.id = l.profession_id
    left join question_translations qt
      on qt.question_id = qu.id and qt.lang = p_lang
    left join question_translations qtf
      on qtf.question_id = qu.id and qtf.lang = 'fr'
    where p.slug = p_profession_slug and m.is_active = true
    order by md5(qu.id::text || p_seed::text)
    limit greatest(p_count, 1)
  ) sub;
$$;

grant execute on function public.get_challenge_questions(text, integer, integer, text)
  to anon, authenticated;

-- >>> supabase/migrations/0009_offline_pack_rpc.sql <<<

-- =============================================================================
-- ScoolFree — Migration 0009 : RPC de pack hors-ligne (Phase 6)
--
-- get_offline_pack : renvoie TOUT le contenu d'un métier (niveaux → modules →
-- leçon+cartes → questions AVEC solutions et explications) en un seul JSON,
-- destiné au téléchargement de packs (Premium, INTAKE 6.2).
--
-- ⚠️ Assouplissement contrôlé de l'anti-triche (voir ADR-008) : les solutions
-- ne sont exposées que par CETTE RPC, prévue pour le mode hors-ligne. L'app ne
-- l'appelle que pour télécharger un pack (fonctionnalité Premium).
-- Ré-exécutable.
-- =============================================================================

create or replace function public.get_offline_pack(
  p_profession_slug text,
  p_lang text default 'fr'
)
returns jsonb
language sql
security definer
set search_path = public
as $$
  select jsonb_build_object(
    'profession', jsonb_build_object(
      'id', p.id, 'slug', p.slug,
      'name', coalesce(
        (select pt.name from profession_translations pt
          where pt.profession_id = p.id and pt.lang = p_lang),
        (select pt.name from profession_translations pt
          where pt.profession_id = p.id and pt.lang = 'fr'),
        p.slug)
    ),
    'levels', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'id', l.id, 'code', l.code, 'sort_order', l.sort_order,
        'modules', (
          select coalesce(jsonb_agg(jsonb_build_object(
            'id', m.id, 'slug', m.slug, 'sort_order', m.sort_order,
            'title', coalesce(
              (select mt.title from module_translations mt
                where mt.module_id = m.id and mt.lang = p_lang),
              (select mt.title from module_translations mt
                where mt.module_id = m.id and mt.lang = 'fr'),
              m.slug),
            'lesson', (
              select jsonb_build_object(
                'title', coalesce(
                  (select lt.title from lesson_translations lt
                    where lt.lesson_id = le.id and lt.lang = p_lang),
                  (select lt.title from lesson_translations lt
                    where lt.lesson_id = le.id and lt.lang = 'fr'), ''),
                'duration', le.duration_estimate_minutes,
                'cards', (
                  select coalesce(jsonb_agg(jsonb_build_object(
                    'order', c.card_order, 'type', c.type,
                    'content', coalesce(
                      (select ct.content from lesson_card_translations ct
                        where ct.card_id = c.id and ct.lang = p_lang),
                      (select ct.content from lesson_card_translations ct
                        where ct.card_id = c.id and ct.lang = 'fr'), '')
                  ) order by c.card_order), '[]'::jsonb)
                  from lesson_cards c where c.lesson_id = le.id
                )
              )
              from lessons le where le.module_id = m.id
              order by le.sort_order limit 1
            ),
            'questions', (
              select coalesce(jsonb_agg(jsonb_build_object(
                'id', q.id, 'format', q.format, 'difficulty', q.difficulty,
                'code_snippet', q.code_snippet,
                'question_text', coalesce(
                  (select qt.question_text from question_translations qt
                    where qt.question_id = q.id and qt.lang = p_lang),
                  (select qt.question_text from question_translations qt
                    where qt.question_id = q.id and qt.lang = 'fr'), ''),
                'explanation', coalesce(
                  (select qt.correct_answer_explanation from question_translations qt
                    where qt.question_id = q.id and qt.lang = p_lang),
                  (select qt.correct_answer_explanation from question_translations qt
                    where qt.question_id = q.id and qt.lang = 'fr')),
                'memory_tip', coalesce(
                  (select qt.memory_tip from question_translations qt
                    where qt.question_id = q.id and qt.lang = p_lang),
                  (select qt.memory_tip from question_translations qt
                    where qt.question_id = q.id and qt.lang = 'fr')),
                'options', (
                  select coalesce(jsonb_agg(jsonb_build_object(
                    'key', ch.choice_key,
                    'content', coalesce(
                      (select cht.content from question_choice_translations cht
                        where cht.choice_id = ch.id and cht.lang = p_lang),
                      (select cht.content from question_choice_translations cht
                        where cht.choice_id = ch.id and cht.lang = 'fr'),
                      ch.content_code),
                    'is_correct', ch.is_correct,
                    'correct_order', ch.correct_order,
                    'wrong_explanation', (
                      select cht.explanation from question_choice_translations cht
                        where cht.choice_id = ch.id and cht.lang = p_lang)
                  ) order by ch.sort_order), '[]'::jsonb)
                  from question_choices ch where ch.question_id = q.id
                ),
                'pairs', (
                  select coalesce(jsonb_agg(jsonb_build_object(
                    'left', pr.left_code,
                    'right', coalesce(
                      (select prt.right_text from question_pair_translations prt
                        where prt.pair_id = pr.id and prt.lang = p_lang),
                      (select prt.right_text from question_pair_translations prt
                        where prt.pair_id = pr.id and prt.lang = 'fr'), '')
                  ) order by pr.pair_order), '[]'::jsonb)
                  from question_pairs pr where pr.question_id = q.id
                )
              ) order by q.sort_order), '[]'::jsonb)
              from questions q where q.module_id = m.id
            )
          ) order by m.sort_order), '[]'::jsonb)
          from modules m where m.level_id = l.id and m.is_active = true
        )
      ) order by l.sort_order), '[]'::jsonb)
      from levels l where l.profession_id = p.id
    )
  )
  from professions p
  where p.slug = p_profession_slug;
$$;

grant execute on function public.get_offline_pack(text, text) to anon, authenticated;
