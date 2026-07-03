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
