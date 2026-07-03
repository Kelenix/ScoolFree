# Architecture — ScoolFree

> Vue d'ensemble technique. Détaillée au fil des phases. Décisions structurantes
> tracées dans `DECISION_LOG.md`.

## Stack

| Couche | Choix | ADR |
|--------|-------|-----|
| UI | Flutter (Material 3), thème custom clair/sombre | — |
| État | Riverpod (providers manuels, sans BuildContext) | ADR-001 |
| Navigation | go_router (gardes auth, deep links) | ADR-002 |
| Modèles | freezed + json_serializable | — |
| Backend | Supabase (Postgres, Auth, Storage, Edge Functions) | — |
| Sécurité contenu | RLS + sécurité colonne + RPC `check_answer` | ADR-003 |
| i18n UI | ARB (`fr` défaut, `en` préparé) | — |
| i18n contenu | Tables de traduction Supabase (Approche B) | ADR-004 |

> Note codegen : `riverpod_generator`/`riverpod_lint` sont volontairement écartés
> (incompatibilité de versions avec freezed 3 au moment du setup) ; on utilise
> l'API Riverpod manuelle, 100 % stable. À réévaluer quand l'écosystème s'aligne.

## Organisation du code (feature-first, en couches)

```
lib/
├── main.dart                 # bootstrap : init Supabase (si config) + ProviderScope
├── app.dart                  # MaterialApp.router : thème, i18n, routeur
├── core/
│   ├── config/               # env (--dart-define)
│   ├── supabase/             # providers client Supabase + état d'auth
│   └── theme/                # tokens, ThemeData, extension ScoolColors
├── routing/                  # go_router
├── l10n/                     # ARB + localisations générées
├── features/<feature>/
│   ├── presentation/         # écrans, widgets
│   ├── application/          # notifiers/controllers Riverpod
│   ├── domain/               # entités (freezed), use cases
│   └── data/                 # repositories, datasources Supabase
└── shared/widgets/           # composants du design system (bouton, carte, barre)
```

Dépendances dirigées vers le `domain`. La logique ne vit jamais dans les widgets
(notifiers/use cases). Les secrets ne sont jamais en dur (`--dart-define`).

## Flux applicatif (cible Phase 1)

```mermaid
flowchart TD
    A[Lancement] --> B{Session Supabase ?}
    B -- non --> C[Auth: email/mdp + Google]
    B -- oui --> D{Onboarding fait ?}
    C --> D
    D -- non --> E[Quiz d'orientation + objectif]
    D -- oui --> F[Accueil: streak, objectif, Continuer]
    F --> G[Parcours -> Niveau -> Module]
    G --> H[Leçon cartes] --> I[Quiz 7 formats]
    I --> J[RPC check_answer côté serveur]
    J --> K[Feedback + XP + vies + répétition espacée]
```

## Sécurité (transversale, dès la Phase 0)

- **RLS** activée sur toutes les tables ; un utilisateur n'accède qu'à ses données.
- **Anti-triche** : les solutions ne quittent jamais le serveur avant validation
  (colonnes masquées + RPC `check_answer` en Phase 1). Voir ADR-003.
- **Tokens** de session : stockage sécurisé (Keychain/Keystore) via
  `flutter_secure_storage` (câblé en Phase 1 auth).
- **Secrets** hors binaire (`--dart-define` ; `service_role` uniquement serveur).
- **RGPD** : suppression de compte fonctionnelle prévue dès le MVP (Edge Function).

## Flavors & environnements

`dev` / `staging` / `prod` via `--dart-define` (URL/clé par environnement). Mis en
place complet lors de la préparation CI (phase publication).

## Plateformes

Android d'abord (vérification locale sur Windows). iOS : build/signature sur
macOS/CI (tâche manuelle ultérieure).
