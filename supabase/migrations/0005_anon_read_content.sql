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
