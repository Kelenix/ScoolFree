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
