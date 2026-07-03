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
