-- =============================================================================
-- ScoolFree — Migration 0010 : progression utilisateur persistée
-- Table 1:1 avec public.users. Miroir serveur de ProgressState (app Flutter).
-- Corrige la perte de progression à la reconnexion : la progression n'était
-- jusqu'ici stockée que localement (SharedPreferences), jamais en base.
-- RLS activée : chacun n'accède qu'à SA progression.
-- Idempotente et rejouable.
-- =============================================================================

create table if not exists public.user_progress (
  user_id             uuid        primary key references public.users (id) on delete cascade,
  total_xp            integer     not null default 0,
  streak              integer     not null default 0,
  streak_freezes      integer     not null default 2,
  weekly_xp           integer     not null default 0,
  week_index          integer,
  last_week_xp        integer     not null default 0,
  seconds_today       integer     not null default 0,
  day_key             text,
  quizzes_completed   integer     not null default 0,
  perfect_quizzes     integer     not null default 0,
  total_correct       integer     not null default 0,
  total_answered      integer     not null default 0,
  total_seconds       integer     not null default 0,
  last_active_ms      bigint,
  first_launch_ms     bigint,
  last_module_id      text,
  last_module_title   text,
  completed_module_ids text[]     not null default '{}',
  history             jsonb       not null default '[]'::jsonb,
  updated_at          timestamptz not null default now()
);

comment on table public.user_progress is
  'Progression persistée (XP, streak, stats, historique, modules terminés), miroir serveur de ProgressState. Source de vérité pour la restauration à la reconnexion.';

drop trigger if exists trg_user_progress_updated_at on public.user_progress;
create trigger trg_user_progress_updated_at
  before update on public.user_progress
  for each row execute function public.set_updated_at();

-- -----------------------------------------------------------------------------
-- RLS : un utilisateur ne voit et ne modifie que sa propre progression.
-- -----------------------------------------------------------------------------
alter table public.user_progress enable row level security;

drop policy if exists "user_progress_select_own" on public.user_progress;
create policy "user_progress_select_own"
  on public.user_progress for select
  using (auth.uid() = user_id);

drop policy if exists "user_progress_insert_own" on public.user_progress;
create policy "user_progress_insert_own"
  on public.user_progress for insert
  with check (auth.uid() = user_id);

drop policy if exists "user_progress_update_own" on public.user_progress;
create policy "user_progress_update_own"
  on public.user_progress for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- -----------------------------------------------------------------------------
-- Le profil ET la progression sont créés automatiquement à l'inscription.
-- (Version étendue de handle_new_user — voir 0001. SECURITY DEFINER.)
-- -----------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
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

  insert into public.user_progress (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

-- -----------------------------------------------------------------------------
-- Backfill : garantit une ligne de progression pour chaque compte existant.
-- -----------------------------------------------------------------------------
insert into public.user_progress (user_id)
select id from public.users
on conflict (user_id) do nothing;
