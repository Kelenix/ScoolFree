# Supabase — schéma & contenu ScoolFree

Ce dossier contient le schéma versionné (migrations) et le seed de contenu généré.

## Ordre d'application

1. `migrations/0001_extensions_and_functions.sql` — extensions + fonctions utilitaires.
2. `migrations/0002_users.sql` — profil utilisateur + trigger d'inscription + RLS.
3. `migrations/0003_content.sql` — tables de contenu (Approche B multilingue).
4. `migrations/0004_rls_content.sql` — RLS + sécurité colonne (anti-triche).
5. Contenu pédagogique (généré, idempotent) :
   - **SQL Editor** : `seed/parts/seed_part_01.sql` → `seed_part_07.sql`, **dans l'ordre**
     (le fichier unique dépasse la limite de taille de l'éditeur).
   - **psql / connexion directe** : `seed/seed_content_generated.sql` (fichier unique).

## Comment appliquer

### Option A — SQL Editor (le plus simple, projet hébergé)
Copier-coller le contenu de chaque fichier **dans l'ordre** ci-dessus dans le
SQL Editor du dashboard Supabase, et exécuter.

### Option B — Supabase CLI
```bash
supabase link --project-ref <votre-ref>
supabase db push            # applique les migrations
# puis exécuter le seed :
psql "$DATABASE_URL" -f supabase/seed/seed_content_generated.sql
```

## Régénérer le seed

Le seed est **généré** à partir des dossiers JSON de contenu (ne pas l'éditer à la main) :

```bash
dart run tool/generate_seed.dart
```

Le générateur utilise des UUID déterministes : ré-exécuter le seed ne crée jamais
de doublon (`on conflict (id) do update`).

## Sécurité — points clés

- **RLS activée sur toutes les tables.** Aucune table sans policy.
- Le contenu est **lisible par les utilisateurs authentifiés** uniquement (lecture seule).
- Les colonnes « solution » (`is_correct`, `correct_order`, `correct_answer_explanation`,
  explications de mauvaises réponses) sont **masquées au client** par des GRANT de
  colonnes ciblés ; les tables d'appariement (`question_pairs*`) ne sont pas lisibles
  côté client du tout. La correction passera par une RPC `check_answer` (Phase 1).
- Les écritures de contenu se font via le rôle `service_role` (import), qui contourne
  la RLS — d'où l'absence de policy insert/update/delete côté client.
