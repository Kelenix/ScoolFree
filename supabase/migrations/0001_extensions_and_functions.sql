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
