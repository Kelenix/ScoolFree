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
