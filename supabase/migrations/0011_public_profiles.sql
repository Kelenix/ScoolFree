-- =============================================================================
-- ScoolFree — Migration 0011 : profils publics opt-in (Phase 5.2 / Inc-24)
-- Opt-in STRICT + contrôle granulaire de la visibilité (parcours/badges/rang/stats).
-- Lecture inter-utilisateurs UNIQUEMENT via la RPC `get_public_profile`
-- (SECURITY DEFINER) : la RLS de `users` reste own-row. Idempotente.
-- =============================================================================

alter table public.users
  add column if not exists is_public            boolean not null default false,
  add column if not exists public_show_parcours boolean not null default true,
  add column if not exists public_show_badges   boolean not null default true,
  add column if not exists public_show_rank     boolean not null default true,
  add column if not exists public_show_stats    boolean not null default true,
  add column if not exists public_code          text;

-- Code partageable stable, dérivé de l'id (déterministe → unique). Backfill.
update public.users
  set public_code = upper(substr(md5(id::text), 1, 8))
  where public_code is null;

create unique index if not exists users_public_code_key
  on public.users (public_code);

-- Le profil, la progression ET le code public sont créés à l'inscription.
-- (Version étendue de handle_new_user — voir 0001/0010. SECURITY DEFINER.)
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id, display_name, avatar_url, public_code)
  values (
    new.id,
    coalesce(
      nullif(new.raw_user_meta_data ->> 'full_name', ''),
      nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
      ''
    ),
    new.raw_user_meta_data ->> 'avatar_url',
    upper(substr(md5(new.id::text), 1, 8))
  )
  on conflict (id) do nothing;

  insert into public.user_progress (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

-- -----------------------------------------------------------------------------
-- RPC : profil public d'un utilisateur, par son code partageable.
-- Renvoie NULL si le code est inconnu OU si le profil n'est pas public.
-- Chaque donnée n'est incluse que si SA section (ou les badges, qui en dérivent)
-- est activée → le contrôle granulaire est appliqué CÔTÉ SERVEUR.
-- -----------------------------------------------------------------------------
create or replace function public.get_public_profile(p_code text)
returns jsonb
language sql
security definer
set search_path = public
stable
as $$
  select case when u.is_public then jsonb_build_object(
    'display_name',   u.display_name,
    'avatar_url',     u.avatar_url,
    'public_code',    u.public_code,
    'member_since',   u.created_at,
    'show_parcours',  u.public_show_parcours,
    'show_badges',    u.public_show_badges,
    'show_rank',      u.public_show_rank,
    'show_stats',     u.public_show_stats,
    'total_xp',       case when u.public_show_rank  or u.public_show_badges then p.total_xp end,
    'streak',         case when u.public_show_stats or u.public_show_badges then p.streak end,
    'quizzes_completed', case when u.public_show_stats or u.public_show_badges then p.quizzes_completed end,
    'perfect_quizzes',   case when u.public_show_stats or u.public_show_badges then p.perfect_quizzes end,
    'total_correct',  case when u.public_show_stats or u.public_show_badges then p.total_correct end,
    'total_answered', case when u.public_show_stats or u.public_show_badges then p.total_answered end,
    'total_seconds',  case when u.public_show_stats then p.total_seconds end,
    'completed_count', case when u.public_show_parcours or u.public_show_badges
                         then coalesce(array_length(p.completed_module_ids, 1), 0) end,
    'profession_name', case when u.public_show_parcours then (
                          select pt.name from public.profession_translations pt
                          where pt.profession_id = u.recommended_profession_id and pt.lang = 'fr'
                          limit 1) end
  ) else null end
  from public.users u
  left join public.user_progress p on p.user_id = u.id
  where u.public_code = upper(trim(p_code));
$$;

grant execute on function public.get_public_profile(text) to anon, authenticated;
