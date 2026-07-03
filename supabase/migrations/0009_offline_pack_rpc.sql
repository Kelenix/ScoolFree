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
